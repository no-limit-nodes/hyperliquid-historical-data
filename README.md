<h1 align="center">Hyperliquid Historical Data: Fills, Funding and Order Book Snapshots in Parquet</h1>

<p align="center">
  <b>Download a free sample of Hyperliquid historical data and query it with DuckDB in two commands.</b><br>
  <sub>Seven tested recipes for backtesting perps: taker and maker fees, true volume, wallet results, funding, spread, fill checks and liquidations. Data from <a href="https://nolimitnodes.com/products/trading-datasets/hyperliquid-historical">NoLimitNodes</a>.</sub>
</p>

<p align="center">
  <a href="./LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/license-MIT-lightgrey?style=flat-square"></a>
  <a href="#quickstart"><img alt="Python" src="https://img.shields.io/badge/language-Python-3776AB?style=flat-square"></a>
  <a href="./queries/"><img alt="DuckDB" src="https://img.shields.io/badge/query-DuckDB-FFF000?style=flat-square"></a>
  <a href="./SCHEMA.md"><img alt="9 tables" src="https://img.shields.io/badge/tables-9-green?style=flat-square"></a>
  <a href="https://nolimitnodes.com/products/trading-datasets/hyperliquid-historical"><img alt="Powered by NoLimitNodes" src="https://img.shields.io/badge/powered%20by-NoLimitNodes-FBDE00?style=flat-square&labelColor=000000"></a>
</p>

<p align="center">
  <a href="#quickstart">Quickstart</a> ·
  <a href="#what-is-in-the-data">Tables</a> ·
  <a href="#recipes">Recipes</a> ·
  <a href="#checks-before-you-trust-a-backtest">Checks</a> ·
  <a href="#get-the-full-history">Full history</a> ·
  <a href="#faq">FAQ</a>
</p>

---

> [!NOTE]
> This is an independent project, not affiliated with Hyperliquid. Nothing here is financial advice.

## Where to get Hyperliquid historical data

NoLimitNodes publishes Hyperliquid history as Parquet files: fills with price, size, fee, side and wallet, plus funding payments, order book snapshots, deposits, withdrawals and validator records. A free sample with up to 100 real rows from each of the 9 tables is public and needs no account. This repository downloads that sample, checks it, and runs ready-made queries on it.

## Quickstart

You need Python 3.9 or newer.

```sh
git clone https://github.com/no-limit-nodes/hyperliquid-historical-data.git
cd hyperliquid-historical-data
pip install -r requirements.txt   # installs duckdb
python download_sample.py         # 120 KB, verified against SHA-256 checksums
python run.py                     # runs every recipe
```

Run one recipe by name, or point the runner at your own files:

```sh
python run.py order_book_spread
python run.py --data /path/to/export   # a folder that contains tables/*.parquet
```

## What is in the data

The dataset has 9 tables and 124 typed columns.

| Table | One row is | Key columns |
| --- | --- | --- |
| `swaps` | One fill | `coin`, `wallet`, `direction`, `px`, `sz`, `notional_usd`, `fee`, `closed_pnl`, `is_taker`, `is_liquidation`, `tid` |
| `funding` | A funding payment for one user and coin | `user`, `coin`, `funding_amount`, `szi`, `funding_rate`, `event_time` |
| `l2-order-book-snapshots` | The order book for a coin at one moment | `coin`, `exchange_time`, `bid_px`, `bid_sz`, `ask_px`, `ask_sz` |
| `ledger-updates` | An account change that is not a trade, such as a transfer or vault move | `delta_type`, `user`, `destination`, `token`, `amount`, `usdc_value` |
| `deposits` | A deposit by a user | `user`, `amount`, `event_time` |
| `withdrawals` | A withdrawal by a user | `user`, `amount`, `is_finalized`, `event_time` |
| `delegations` | A stake delegated to, or removed from, a validator | `user`, `validator`, `amount`, `is_undelegate` |
| `validator-rewards` | A reward paid to a validator | `validator`, `reward` |
| `gossip-auctions` | A gossip auction record | `slot_id`, `previous_winner`, `end_gas` |

Prices and sizes are stored as exact decimals. Order book columns are arrays sorted from the best price outward, and the sample has 20 levels on each side.

The full column list for all 9 tables is in [SCHEMA.md](./SCHEMA.md).

## Recipes

Each recipe is one SQL file in [`queries/`](./queries/). They read `tables/<name>.parquet`, so they work on the free sample and on a full export without changes.

| Recipe | Question it answers |
| --- | --- |
| [`maker_vs_taker_fees`](./queries/maker_vs_taker_fees.sql) | What do takers pay compared with makers? |
| [`true_volume`](./queries/true_volume.sql) | What is the traded volume without counting each trade twice? |
| [`wallet_pnl`](./queries/wallet_pnl.sql) | What did each wallet trade, realise and pay in fees? |
| [`funding_by_side`](./queries/funding_by_side.sql) | How much funding did longs and shorts pay or receive? |
| [`order_book_spread`](./queries/order_book_spread.sql) | What was the spread and the depth near the top of book? |
| [`fill_check`](./queries/fill_check.sql) | Could my order size have been filled near the best price? |
| [`liquidations`](./queries/liquidations.sql) | Which fills were liquidations? |

### Taker and maker fees

```sql
SELECT CASE WHEN is_taker THEN 'taker' ELSE 'maker' END AS side,
       count(*)                                    AS fills,
       round(sum(CAST(notional_usd AS DOUBLE)), 2) AS value_usd,
       round(sum(CAST(fee AS DOUBLE)), 4)          AS fees
FROM 'tables/swaps.parquet'
GROUP BY side
ORDER BY side;
```

Result on sample version 2026-09-08-v4:

| side | fills | value_usd | fees |
| --- | --- | --- | --- |
| maker | 50 | 3223.7 | 0.0205 |
| taker | 50 | 3223.7 | 1.1091 |

Takers usually pay a higher fee than makers, so a backtest that ignores this can turn a losing strategy into a winning one on paper. Fees can be charged in different tokens, so check `fee_token` before you add them up across markets.

### Volume without double counting

Each trade appears as two fills, one for the maker and one for the taker, that share one `tid`.

```sql
SELECT coin, market_type,
       count(*)            AS fills,
       count(DISTINCT tid) AS trades,
       round(sum(CAST(notional_usd AS DOUBLE)) FILTER (WHERE is_taker = 1), 2) AS traded_volume_usd
FROM 'tables/swaps.parquet'
GROUP BY coin, market_type;
```

| coin | market_type | fills | trades | traded_volume_usd |
| --- | --- | --- | --- | --- |
| @1 | SPOT | 100 | 50 | 3223.7 |

Adding up every fill would report 6,447.40, which is double the real volume.

### Spread and depth

```sql
SELECT coin,
       count(*) AS snapshots,
       round(avg(CAST(ask_px[1] - bid_px[1] AS DOUBLE)
                 / CAST((ask_px[1] + bid_px[1]) / 2 AS DOUBLE)) * 1e4, 4) AS avg_spread_bps,
       round(avg(list_sum(CAST(bid_sz[1:5] AS DOUBLE[]))), 3) AS avg_bid_size_top5,
       round(avg(list_sum(CAST(ask_sz[1:5] AS DOUBLE[]))), 3) AS avg_ask_size_top5
FROM 'tables/l2-order-book-snapshots.parquet'
GROUP BY coin;
```

| coin | snapshots | avg_spread_bps | avg_bid_size_top5 | avg_ask_size_top5 |
| --- | --- | --- | --- | --- |
| BTC | 100 | 0.1389 | 9.313 | 19.562 |

[`fill_check.sql`](./queries/fill_check.sql) goes one step further. It walks the ask side of each snapshot and returns the average price you would have paid for a given size, so you can see the slippage a backtest should charge.

### Add funding to a perps backtest

A position can win on price and still lose on funding. Join `funding` to `swaps` on the coin, and on `user` and `wallet`, then add both to get the full result. [`funding_by_side.sql`](./queries/funding_by_side.sql) splits funding by long and short using the sign of `szi`.

## Checks before you trust a backtest

- **Match both sides of a trade.** Use `tid` to group the fills that belong to one trade. This stops volume from being counted twice.
- **Separate rebates from fees.** `fee_is_rebate` marks fills where the trader was paid. Do not add those as costs.
- **Use the right time column.** `ingested_at` and `ingested_ts` show when a row was saved. Use `block_time` or `exchange_time` for trading time.
- **Check the fee token.** In the sample, fees are charged in both USDC and HFUN. Convert before you sum.
- **The order book is snapshots, not every change.** Check the depth in the sample before you plan a market-making test.
- **The sample is small on purpose.** Its fills cover one spot market, its funding rows cover one coin and one funding time, and it has no liquidations. Use it to check the schema and your queries, not to draw conclusions.

## Get the full history

The free sample is for checking the schema and testing your queries. The paid data covers all 9 tables for the period you choose.

| Period | Price |
| --- | --- |
| Latest month | $200 |
| Last 6 months | $840 |
| Last 12 months | $1,200 |

It is one payment in USDC or SOL from a Solana wallet, and nothing renews. Confirm the dates and coverage on the product page before you pay: [Hyperliquid historical data](https://nolimitnodes.com/products/trading-datasets/hyperliquid-historical).

For other chains and programs, see the [NoLimitNodes trading datasets](https://nolimitnodes.com/products/trading-datasets).

## FAQ

**Where can I download Hyperliquid historical data for free?**
Run `python download_sample.py`. It fetches the free sample ZIP from NoLimitNodes, which has up to 100 real rows from each of the 9 tables. No account or API key is needed.

**What format is the data in?**
Parquet. It opens in DuckDB, pandas, Polars, Spark and ClickHouse without conversion.

**Does it include liquidations?**
Yes. Fills have an `is_liquidation` column, plus the liquidated user, the mark price and the method. The free sample happens to have none, so [`liquidations.sql`](./queries/liquidations.sql) returns zero rows on it.

**Can I follow one wallet?**
Yes. Filter `swaps` by `wallet` and `funding` by `user`. `closed_pnl` shows the profit or loss when a position is reduced.

**Is the full order book included?**
The data has order book snapshots, not every order change.

**Can I use these queries on my own files?**
Yes. Pass `--data` with any folder that contains `tables/*.parquet` in the same schema.

## License

The code in this repository is under the [MIT License](./LICENSE). The sample data is downloaded from nolimitnodes.com and is covered by the [NoLimitNodes terms](https://nolimitnodes.com/terms).

## Related repositories

More open-source tools from NoLimitNodes:

- [pumpfun-historical-data](https://github.com/no-limit-nodes/pumpfun-historical-data): Pump.fun historical data sample with DuckDB backtesting recipes
- [nolimitnodes-solana-data-examples](https://github.com/no-limit-nodes/nolimitnodes-solana-data-examples): DuckDB and Python examples for Solana swap and block datasets
- [solana-block-archive-verifier](https://github.com/no-limit-nodes/solana-block-archive-verifier): Verify a Solana block archive against SHA-256 manifests

See [all NoLimitNodes repositories](https://github.com/no-limit-nodes).
