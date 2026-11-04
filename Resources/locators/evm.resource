*** Settings ***
Documentation       EVM / multichain locators (Android). testIDs land as resource-id with an empty
...                 content-desc, so each uses the dual resource-id/content-desc xpath. Chain-suffixed
...                 rows use the literal chain id (algorand / ethereum).


*** Variables ***
# --- Account options → Networks section ---
${EVM_NETWORKS_TITLE}               xpath=//*[@resource-id='account_networks_title' or @content-desc='account_networks_title']
${EVM_NET_ALGO_ROW}                 xpath=//*[@resource-id='account_network_algorand' or @content-desc='account_network_algorand']
${EVM_NET_ALGO_COPY}                xpath=//*[@resource-id='account_network_algorand_copy' or @content-desc='account_network_algorand_copy']
${EVM_NET_ALGO_QR}                  xpath=//*[@resource-id='account_network_algorand_qr' or @content-desc='account_network_algorand_qr']
${EVM_NET_ALGO_EXPAND}              xpath=//*[@resource-id='account_network_algorand_expand' or @content-desc='account_network_algorand_expand']
${EVM_NET_ETH_ROW}                  xpath=//*[@resource-id='account_network_ethereum' or @content-desc='account_network_ethereum']
${EVM_NET_ETH_ADD}                  xpath=//*[@resource-id='account_network_ethereum_add' or @content-desc='account_network_ethereum_add']
${EVM_NET_ETH_COPY}                 xpath=//*[@resource-id='account_network_ethereum_copy' or @content-desc='account_network_ethereum_copy']
${EVM_NET_ETH_QR}                   xpath=//*[@resource-id='account_network_ethereum_qr' or @content-desc='account_network_ethereum_qr']
${EVM_ALGO_MIN_BALANCE}             xpath=//*[@resource-id='account_algorand_min_balance' or @content-desc='account_algorand_min_balance']
${EVM_OPT_REKEY}                    xpath=//*[@resource-id='account_option_rekey-account' or @content-desc='account_option_rekey-account']

# --- Account-type info sheet ---
${EVM_TYPE_INFO_BUTTON}             xpath=//*[@resource-id='account-type-info-button' or @content-desc='account-type-info-button']
${EVM_TYPE_INFO_LEARN_MORE}         xpath=//*[@resource-id='account-type-info-learn-more-button' or @content-desc='account-type-info-learn-more-button']
${EVM_UNREACHABLE_NOTE}             xpath=//*[@resource-id='account_networks_unreachable_note' or @content-desc='account_networks_unreachable_note']
${EVM_UNREACHABLE_LEARN_MORE}       xpath=//*[@resource-id='account_networks_unreachable_learn_more' or @content-desc='account_networks_unreachable_learn_more']

# --- Wallet structure (multichain) ---
# 'See wallet structure' toggle has no testID — tap by its label.
${EVM_SEE_WALLET_STRUCTURE}         xpath=//*[@text='See wallet structure' or @content-desc='See wallet structure']
${EVM_STRUCTURE_ROW_ANY}            xpath=//*[starts-with(@resource-id,'account_structure_row_') or starts-with(@content-desc,'account_structure_row_')]
${EVM_STRUCTURE_ADDR_ETH}           xpath=//*[@resource-id='account_structure_address_ethereum' or @content-desc='account_structure_address_ethereum']
${EVM_CHAIN_ICON_ETH}               xpath=//*[@resource-id='chain_icon_ethereum' or @content-desc='chain_icon_ethereum' or @resource-id='chain_icon_stack_ethereum' or @content-desc='chain_icon_stack_ethereum']

# --- Asset network filter (home assets list) ---
${EVM_ASSET_FILTER}                 xpath=//*[@resource-id='asset_network_filter' or @content-desc='asset_network_filter']
${EVM_ASSET_FILTER_ALL}             xpath=//*[@resource-id='asset_network_filter_all' or @content-desc='asset_network_filter_all']
${EVM_ASSET_FILTER_ALGO}            xpath=//*[@resource-id='asset_network_filter_algorand' or @content-desc='asset_network_filter_algorand']
${EVM_ASSET_FILTER_ETH}             xpath=//*[@resource-id='asset_network_filter_ethereum' or @content-desc='asset_network_filter_ethereum']

# --- Add-asset network chips (Add Asset search; from build config, fund-free) ---
${EVM_ADD_ASSET_FILTER_ALGO}        xpath=//*[@resource-id='add_asset_network_filter_algorand' or @content-desc='add_asset_network_filter_algorand']
${EVM_ADD_ASSET_FILTER_ETH}         xpath=//*[@resource-id='add_asset_network_filter_ethereum' or @content-desc='add_asset_network_filter_ethereum']

# The add-network success toast carries no testID — assert by text.
${EVM_TOAST_ETH_ADDED}              Ethereum added

# --- Phase 3: EVM dApp transaction review (needs wc-harness + a funded EVM account) ---
${EVM_REVIEW_AMOUNT}                xpath=//*[@resource-id='ethereum_review_amount' or @content-desc='ethereum_review_amount']
${EVM_REVIEW_SENDER}                xpath=//*[@resource-id='ethereum_review_sender' or @content-desc='ethereum_review_sender']
${EVM_REVIEW_ASSET}                 xpath=//*[@resource-id='ethereum_review_asset' or @content-desc='ethereum_review_asset']
${EVM_REVIEW_FEE}                   xpath=//*[@resource-id='ethereum_review_fee' or @content-desc='ethereum_review_fee']
${EVM_REVIEW_VIEW_DETAILS}          xpath=//*[@resource-id='ethereum_view_details' or @content-desc='ethereum_view_details']
${EVM_REVIEW_PREVIEW_ROW}           xpath=//*[@resource-id='transaction_preview_row' or @content-desc='transaction_preview_row']
${EVM_APPROVAL_ASSET}               xpath=//*[@resource-id='ethereum_approval_asset' or @content-desc='ethereum_approval_asset']
${EVM_APPROVAL_SPENDER}             xpath=//*[@resource-id='ethereum_approval_spender' or @content-desc='ethereum_approval_spender']
${EVM_APPROVAL_REVOKE_NOTE}         xpath=//*[@resource-id='ethereum_approval_revoke_note' or @content-desc='ethereum_approval_revoke_note']
${EVM_CONTRACT_CALL_WARNING}        xpath=//*[@resource-id='ethereum_contract_call_warning' or @content-desc='ethereum_contract_call_warning']
