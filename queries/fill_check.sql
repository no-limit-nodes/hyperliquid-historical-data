-- Could an order of a given size have been filled near the top of book?
-- Walks the ask side of each snapshot and returns the average price to buy 5 units.
WITH levels AS (
  SELECT coin, exchange_time,
         CAST(unnest(ask_px) AS DOUBLE) AS px,
         CAST(unnest(ask_sz) AS DOUBLE) AS sz,
         generate_subscripts(ask_px, 1) AS lvl,
         CAST(ask_px[1] AS DOUBLE)      AS best_ask
  FROM 'tables/l2-order-book-snapshots.parquet'
), walked AS (
  SELECT *, sum(sz) OVER (PARTITION BY coin, exchange_time ORDER BY lvl) - sz AS filled_before
  FROM levels
), taken AS (
  SELECT coin, exchange_time, best_ask, px,
         greatest(0, least(sz, 5 - filled_before)) AS take
  FROM walked
)
SELECT coin,
       exchange_time,
       best_ask,
       round(sum(px * take) / sum(take), 2)                          AS avg_fill_px,
       round((sum(px * take) / sum(take) / best_ask - 1) * 1e4, 3)   AS slippage_bps,
       sum(take) >= 5                                                AS fully_filled
FROM taken
GROUP BY coin, exchange_time, best_ask
ORDER BY exchange_time
LIMIT 8;
