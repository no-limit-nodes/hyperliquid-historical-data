-- Spread and depth from the order book snapshots.
-- bid_px / ask_px are arrays sorted from the best price outward; index 1 is the top of book.
SELECT coin,
       count(*)                                                        AS snapshots,
       min(len(bid_px))                                                AS levels_per_side,
       round(avg(CAST(ask_px[1] - bid_px[1] AS DOUBLE)), 4)            AS avg_spread,
       round(avg(CAST(ask_px[1] - bid_px[1] AS DOUBLE)
                 / CAST((ask_px[1] + bid_px[1]) / 2 AS DOUBLE)) * 1e4, 4) AS avg_spread_bps,
       round(avg(list_sum(CAST(bid_sz[1:5] AS DOUBLE[]))), 3) AS avg_bid_size_top5,
       round(avg(list_sum(CAST(ask_sz[1:5] AS DOUBLE[]))), 3) AS avg_ask_size_top5
FROM 'tables/l2-order-book-snapshots.parquet'
GROUP BY coin
ORDER BY coin;
