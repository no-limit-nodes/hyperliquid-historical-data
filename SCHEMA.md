# Hyperliquid historical data schema

Every table and column in the [Hyperliquid historical dataset](https://nolimitnodes.com/products/trading-datasets/hyperliquid-historical) from NoLimitNodes, read from free sample version 2026-09-08-v4. Types are shown as DuckDB reads them from Parquet. Regenerate with `python run.py --schema`.

### delegations

8 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `user` | VARCHAR |
| `validator` | VARCHAR |
| `amount` | DECIMAL(38,18) |
| `is_undelegate` | UTINYINT |

### deposits

6 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `user` | VARCHAR |
| `amount` | DECIMAL(38,18) |

### funding

9 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `user` | VARCHAR |
| `coin` | VARCHAR |
| `funding_amount` | DECIMAL(38,18) |
| `szi` | DECIMAL(38,18) |
| `funding_rate` | DECIMAL(38,18) |

### gossip-auctions

7 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `slot_id` | UBIGINT |
| `previous_winner` | VARCHAR |
| `end_gas` | DECIMAL(38,18) |

### l2-order-book-snapshots

14 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `receipt_time` | TIMESTAMPTZ_NS |
| `exchange_time_ms` | UBIGINT |
| `exchange_time` | TIMESTAMP WITH TIME ZONE |
| `coin` | VARCHAR |
| `bid_px` | DECIMAL(38,18)[] |
| `bid_sz` | DECIMAL(38,18)[] |
| `bid_n` | UINTEGER[] |
| `ask_px` | DECIMAL(38,18)[] |
| `ask_sz` | DECIMAL(38,18)[] |
| `ask_n` | UINTEGER[] |
| `ver_num` | USMALLINT |
| `source_day` | UINTEGER |
| `source_hour` | UTINYINT |
| `ingested_at` | TIMESTAMP WITH TIME ZONE |

### ledger-updates

30 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `users` | VARCHAR[] |
| `delta_type` | VARCHAR |
| `user` | VARCHAR |
| `destination` | VARCHAR |
| `source_dex` | VARCHAR |
| `destination_dex` | VARCHAR |
| `token` | VARCHAR |
| `fee_token` | VARCHAR |
| `amount` | DECIMAL(38,18) |
| `usdc` | DECIMAL(38,18) |
| `usdc_value` | DECIMAL(38,18) |
| `fee` | DECIMAL(38,18) |
| `native_token_fee` | DECIMAL(38,18) |
| `nonce` | UBIGINT |
| `to_perp` | UTINYINT |
| `is_deposit` | UTINYINT |
| `vault` | VARCHAR |
| `requested_usd` | DECIMAL(38,18) |
| `commission` | DECIMAL(38,18) |
| `closing_cost` | DECIMAL(38,18) |
| `basis` | DECIMAL(38,18) |
| `net_withdrawn_usd` | DECIMAL(38,18) |
| `interest_amount` | DECIMAL(38,18) |
| `operation` | VARCHAR |
| `dex` | VARCHAR |
| `raw_delta` | VARCHAR |

### swaps

37 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `ingested_ts` | TIMESTAMP WITH TIME ZONE |
| `coin` | VARCHAR |
| `market_type` | VARCHAR |
| `dex` | VARCHAR |
| `wallet` | VARCHAR |
| `direction` | VARCHAR |
| `direction_type` | VARCHAR |
| `position_action` | VARCHAR |
| `position_side` | VARCHAR |
| `px` | DECIMAL(38,18) |
| `sz` | DECIMAL(38,18) |
| `notional_usd` | DECIMAL(38,18) |
| `closed_pnl` | DECIMAL(38,18) |
| `fee` | DECIMAL(38,18) |
| `fee_token` | VARCHAR |
| `fee_is_rebate` | UTINYINT |
| `liquidity_role` | VARCHAR |
| `is_taker` | UTINYINT |
| `start_position` | DECIMAL(38,18) |
| `builder` | VARCHAR |
| `builder_fee` | DECIMAL(38,18) |
| `oid` | UBIGINT |
| `cloid` | VARCHAR |
| `tid` | UBIGINT |
| `tx_signature` | VARCHAR |
| `tx_index` | UINTEGER |
| `is_twap` | UTINYINT |
| `twap_id` | UBIGINT |
| `node_latency_ms` | INTEGER |
| `is_liquidation` | UTINYINT |
| `liquidated_user` | VARCHAR |
| `mark_px` | DECIMAL(38,18) |
| `liquidation_method` | VARCHAR |
| `input_mint` | VARCHAR |
| `output_mint` | VARCHAR |

### validator-rewards

6 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `validator` | VARCHAR |
| `reward` | DECIMAL(38,18) |

### withdrawals

7 columns, 100 sample rows.

| Column | Type |
| --- | --- |
| `block_number` | UBIGINT |
| `block_time` | TIMESTAMP WITH TIME ZONE |
| `event_time` | TIMESTAMP WITH TIME ZONE |
| `hash` | VARCHAR |
| `user` | VARCHAR |
| `amount` | DECIMAL(38,18) |
| `is_finalized` | UTINYINT |
