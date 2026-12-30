-- What do takers pay compared with makers?
-- Split fills by who took the liquidity, then add value and fees.
SELECT CASE WHEN is_taker THEN 'taker' ELSE 'maker' END AS side,
       count(*)                                    AS fills,
       round(sum(CAST(notional_usd AS DOUBLE)), 2) AS value_usd,
       round(sum(CAST(fee AS DOUBLE)), 4)          AS fees
FROM 'tables/swaps.parquet'
GROUP BY side
ORDER BY side;
