-- Traded volume without double counting.
-- Each trade appears as two fills (maker and taker) that share one tid.
-- Count one row per tid, not one row per fill.
SELECT coin,
       market_type,
       count(*)                                          AS fills,
       count(DISTINCT tid)                               AS trades,
       round(sum(CAST(notional_usd AS DOUBLE)), 2)       AS fill_value_usd,
       round(sum(CAST(notional_usd AS DOUBLE)) FILTER (WHERE is_taker = 1), 2) AS traded_volume_usd
FROM 'tables/swaps.parquet'
GROUP BY coin, market_type
ORDER BY traded_volume_usd DESC;
