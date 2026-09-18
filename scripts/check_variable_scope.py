#!/usr/bin/env python3
"""Report ${VARIABLES} a suite uses that nothing in its import graph defines.

Robot resolves variables when a keyword RUNS, not when the suite is parsed, so
`robot --dryrun` passes on a keyword that names a variable which does not exist.
When that keyword also sits inside `Run Keyword And Ignore Error` the failure is
swallowed outright: the step appears to run, does nothing, and the damage shows
up much later somewhere unrelated. Both of today's relaunch bugs were this --
`${BUNDLE_ID}`, defined nowhere, and `${ACCOUNT_SELECTION_BUTTON}`, defined in a
locator file the caller never imported.

Resolution follows each suite's own import graph, so a variable defined in a
file the suite does not import is reported even though it exists elsewhere in
the repo -- which is the half a plain repo-wide grep cannot see.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Robot's own automatic variables, plus the ones the runner injects.
BUILTIN = {
    'EMPTY', 'SPACE', 'True', 'False', 'None', 'null', 'TEMPDIR', 'CURDIR',
    'EXECDIR', 'OUTPUT_DIR', 'OUTPUT_FILE', 'LOG_FILE', 'LOG_LEVEL',
    'TEST_NAME', 'TEST NAME', 'SUITE_NAME', 'SUITE NAME', 'TEST_TAGS',
    'TEST TAGS', 'SUITE_SOURCE', 'SUITE SOURCE', 'TEST_DOCUMENTATION',
    'PREV_TEST_NAME', 'PREV TEST NAME', 'PREV_TEST_STATUS', 'PREV TEST STATUS',
    'PREV_TEST_MESSAGE', 'KEYWORD_STATUS', 'KEYWORD_MESSAGE', 'TEST_STATUS',
    'TEST STATUS', 'TEST_MESSAGE', 'SUITE_STATUS', 'SUITE_MESSAGE', 'DEBUG_FILE',
    'OPTIONS', '\\n',
}

VAR_USE = re.compile(r'[\$@&]\{([^{}\n]+)\}')
SETTING_RESOURCE = re.compile(r'^(?:Resource|Variables)\s+(\S.*?)\s*$', re.I)


def base_name(raw):
    """Strip item access, attribute access and inline maths from a usage."""
    name = raw.split('[')[0].split('.')[0].strip()
    return name


def read(path):
    try:
        with open(path, encoding='utf-8') as handle:
            return handle.read()
    except OSError:
        return ''


def imports_of(path):
    """Resource/Variables imports declared in a file's Settings table."""
    out = []
    in_settings = False
    for line in read(path).splitlines():
        stripped = line.strip()
        if stripped.startswith('***'):
            in_settings = stripped.lower().startswith('*** settings')
            continue
        if not in_settings or not stripped or stripped.startswith('#'):
            continue
        match = SETTING_RESOURCE.match(stripped)
        if match:
            target = match.group(1).split('    ')[0].strip()
            out.append(os.path.normpath(os.path.join(os.path.dirname(path), target)))
    return out


def graph(path, seen=None):
    """A file plus everything it transitively imports."""
    seen = seen if seen is not None else set()
    path = os.path.normpath(path)
    if path in seen or not os.path.exists(path):
        return seen
    seen.add(path)
    for dep in imports_of(path):
        graph(dep, seen)
    return seen


def defined_in(path):
    """Variable names a file defines."""
    names = set()
    if path.endswith('.py'):
        for line in read(path).splitlines():
            match = re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=', line)
            if match:
                names.add(match.group(1))
        return names
    in_vars = False
    for line in read(path).splitlines():
        stripped = line.strip()
        if stripped.startswith('***'):
            in_vars = stripped.lower().startswith('*** variables')
            continue
        if not in_vars or not stripped or stripped.startswith('#'):
            continue
        match = re.match(r'^[\$@&]\{([^}]+)\}', stripped)
        if match:
            names.add(match.group(1).strip())
    return names


def assigned_in(path):
    """Names bound at run time: assignments, loop vars, arguments."""
    names = set()
    for line in read(path).splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith('#'):
            continue
        for match in re.finditer(r'^[\s|]*([\$@&]\{[^}]+\}\s*=?(?:\s*,?\s*[\$@&]\{[^}]+\}\s*=?)*)\s{2,}', line):
            for var in VAR_USE.finditer(match.group(1)):
                names.add(base_name(var.group(1)))
        # Set Global/Suite/Test Variable creates its first argument.
        setter = re.match(r'^\s*(?:\.\.\.\s+)?Set (?:Global|Suite|Test|Local) Variable\s+([\$@&]\{[^}]+\})', stripped, re.I)
        if setter:
            names.add(base_name(VAR_USE.match(setter.group(1)).group(1)))
        if re.match(r'^\s*FOR\b', stripped, re.I):
            for var in VAR_USE.finditer(stripped):
                names.add(base_name(var.group(1)))
        if stripped.upper().startswith('[ARGUMENTS]'):
            for var in VAR_USE.finditer(stripped):
                names.add(base_name(var.group(1)))
        # `${x}=  Keyword` and `${a}  ${b}=  Keyword`
        lead = re.match(r'^\s+((?:[\$@&]\{[^}]+\}\s*,?\s*)+)=', line)
        if lead:
            for var in VAR_USE.finditer(lead.group(1)):
                names.add(base_name(var.group(1)))
    return names


def used_in(path):
    """(name, lineno, text) for each variable read in executable lines."""
    out = []
    section = ''
    for number, line in enumerate(read(path).splitlines(), 1):
        stripped = line.strip()
        if stripped.startswith('***'):
            section = stripped.lower()
            continue
        if not stripped or stripped.startswith('#'):
            continue
        if 'variables' in section or 'settings' in section:
            continue
        for match in VAR_USE.finditer(line):
            raw = match.group(1)
            if raw.startswith('{'):      # ${{ inline python }}
                continue
            # ${300} / ${1.5} are literals, not lookups.
            if re.fullmatch(r'-?\d+(?:\.\d+)?', raw.strip()):
                continue
            out.append((base_name(raw), number, stripped[:100]))
    return out


def main():
    suites = []
    for directory in ('Tests',):
        full = os.path.join(ROOT, directory)
        for name in sorted(os.listdir(full)) if os.path.isdir(full) else []:
            if name.endswith('.robot'):
                suites.append(os.path.join(full, name))

    problems = []
    for suite in suites:
        files = graph(suite)
        defined = set(BUILTIN)
        for path in files:
            defined |= defined_in(path)
            defined |= assigned_in(path)
        for path in sorted(files):
            if path.endswith('.py'):
                continue
            for name, number, text in used_in(path):
                if not name or name in defined:
                    continue
                if name.upper() in {n.upper() for n in defined}:
                    continue
                problems.append((os.path.relpath(suite, ROOT), os.path.relpath(path, ROOT), number, name, text))

    if not problems:
        print('variable-scope gate OK — every ${variable} resolves in its suite.')
        return 0

    seen = set()
    print('Variables used but not defined in the importing suite\'s graph:\n')
    for suite, path, number, name, text in problems:
        key = (path, number, name)
        if key in seen:
            continue
        seen.add(key)
        print(f'  {path}:{number}  ${{{name}}}')
        print(f'      via suite : {suite}')
        print(f'      line      : {text}')
    print(f'\n{len(seen)} unresolved variable use(s).')
    return 1


if __name__ == '__main__':
    sys.exit(main())
