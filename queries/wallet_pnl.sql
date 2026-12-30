-- Result per wallet: fills, volume, realised profit or loss, and fees.
-- closed_pnl is set when a fill reduces a position.
-- fee_is_rebate = 1 means the wallet was paid, so it is not a cost.
-- Fees can be charged in different tokens: check fee_token before summing across markets.
SELECT wallet,
       count(*)                                              AS fills,
       round(sum(CAST(notional_usd AS DOUBLE)), 2)           AS volume_usd,
       round(sum(CAST(closed_pnl AS DOUBLE)), 4)             AS closed_pnl,
       round(sum(CAST(fee AS DOUBLE)) FILTER (WHERE fee_token = 'USDC' AND fee_is_rebate = 0), 4) AS usdc_fees_paid,
       string_agg(DISTINCT fee_token, ',' ORDER BY fee_token) AS fee_tokens
FROM 'tables/swaps.parquet'
GROUP BY wallet
ORDER BY volume_usd DESC, wallet
LIMIT 10;
