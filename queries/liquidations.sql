-- Liquidation fills, with the liquidated user, the mark price and the method.
-- The free sample has no liquidations, so this returns zero rows on it.
SELECT block_time,
       coin,
       liquidated_user,
       direction,
       px,
       sz,
       mark_px,
       liquidation_method,
       round(CAST(notional_usd AS DOUBLE), 2) AS notional_usd
FROM 'tables/swaps.parquet'
WHERE is_liquidation = 1
ORDER BY block_time
LIMIT 20;
