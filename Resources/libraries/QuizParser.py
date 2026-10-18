"""Reads a backup-quiz challenge straight out of the page source.

Why this is not an xpath in the resource file
---------------------------------------------
Android flattens the accessibility tree, so a quiz item's container and the
"Select word #N" label that belongs to it are SIBLINGS, not parent and child.
The obvious locator -

    (//*[@resource-id='cloud_backup_verify_item_0']
        /following-sibling::android.widget.TextView[starts-with(@text,'Select word')])[1]

- is right only while every item's own label is in the tree. It is a list, so
the rows above the viewport are virtualised away; when item 0's label has been
dropped, that xpath silently returns item 1's label instead and the quiz is
answered with the wrong word for item 0. The option it then wants is not offered,
the item is left unanswered, Proceed stays disabled, and the failure reads "the
verify step stayed blocked after every word was answered" - which blames the app.

Measured on v7.2.0-alpha.2, 2026-10-14: item 0 and item 1 BOTH read "Select word
#4" while item 2 read "#8". pickDistinctIndexes guarantees distinct positions, so
two items sharing one is proof the pairing was wrong, not the app.

Pairing by DOCUMENT ORDER over one page source removes the guess: each item takes
the first "Select word" label that follows it and precedes the next item. An item
whose label is missing is reported rather than silently given its neighbour's.
"""

import re

from robot.api.deco import keyword, library

# Both platforms, one parser: Android exposes a testID as resource-id (and content-desc when
# getTestProps is used), iOS as name. The label text is `text` on Android and `label`/`value` on
# iOS. Matching all of them keeps the two repos on identical logic.
ITEM_RE = re.compile(
    r'(?:resource-id|content-desc|name)="(cloud_backup_verify_item_(\d+))"'
)
LABEL_RE = re.compile(r'(?:text|label|value)="Select word #(\d+)"')
OPTION_RE = re.compile(
    r'(?:resource-id|content-desc|name)="cloud_backup_verify_item_(\d+)_option_([a-zA-Z]+)"'
)


@library(scope="GLOBAL")
class QuizParser:
    @keyword("Parse Quiz Challenge")
    def parse_quiz_challenge(self, xml):
        """Returns {item_index: word_position} for every item whose label is present.

        Positions are 1-based, exactly as the label states them.
        """
        marks = []
        for m in ITEM_RE.finditer(xml):
            marks.append((m.start(), "item", int(m.group(2))))
        for m in LABEL_RE.finditer(xml):
            marks.append((m.start(), "label", int(m.group(1))))
        marks.sort()

        pairs = {}
        current = None
        for _, kind, value in marks:
            if kind == "item":
                current = value
            elif current is not None and current not in pairs:
                pairs[current] = value
        return pairs

    @keyword("Parse Quiz Options")
    def parse_quiz_options(self, xml):
        """Returns {item_index: [word, ...]} for the options actually rendered."""
        out = {}
        for m in OPTION_RE.finditer(xml):
            out.setdefault(int(m.group(1)), []).append(m.group(2))
        return out

    @keyword("Choose Quiz Answers")
    def choose_quiz_answers(self, xml, words):
        """Returns {item_index: word} — the answer to tap for each quiz item.

        Prefers the OPTIONS over the label. buildQuestions draws each item's
        distractors from the wordlist with the correct words removed, so an
        item's three options contain exactly one of the three words the quiz is
        asking about. Intersecting an item's options with the passphrase
        therefore usually identifies the answer outright, with no dependence on
        pairing an item to its "Select word #N" label — which is the part that
        breaks, because the label is a sibling on Android and a child on iOS and
        a virtualised list can drop either.

        The intersection is not always unique: the passphrase has twelve words
        and only three are correct, so a distractor may happen to be one of the
        other nine. That is rare (roughly one run in forty) but real, so where
        more than one option is a passphrase word the label decides between
        them, and the label is only consulted then.
        """
        pairs = self.parse_quiz_challenge(xml)
        options = self.parse_quiz_options(xml)
        answers = {}
        for item, offered in options.items():
            candidates = [w for w in offered if w in words]
            if len(candidates) == 1:
                answers[item] = candidates[0]
                continue
            position = pairs.get(item)
            if position is None or position > len(words):
                continue
            expected = words[position - 1]
            answers[item] = expected if expected in offered else (
                candidates[0] if candidates else expected
            )
        return answers
