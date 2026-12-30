-- Funding per coin, split by position side.
-- szi is the signed position size: positive is long, negative is short.
SELECT coin,
       event_time,
       CASE WHEN szi > 0 THEN 'long' ELSE 'short' END   AS side,
       count(*)                                         AS users,
       round(avg(CAST(funding_rate AS DOUBLE)), 8)      AS funding_rate,
       round(sum(CAST(funding_amount AS DOUBLE)), 4)    AS funding_amount
FROM 'tables/funding.parquet'
GROUP BY coin, event_time, side
ORDER BY coin, event_time, side;
