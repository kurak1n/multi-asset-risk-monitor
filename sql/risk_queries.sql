-- Query 1: Model Performance Summary
SELECT
    model,
    confidence,
    COUNT(*) AS observations,

    ROUND(
        COUNT(*) * (1 - confidence / 100.0),
        2
    ) AS expected_exceptions,

    SUM(is_exception) AS observed_exceptions,

    ROUND(
        AVG(is_exception) * 100,
        2
    ) AS exception_rate_pct

FROM risk_backtest

GROUP BY model, confidence

ORDER BY confidence, model;

-- Query 2: Annual Exception Analysis
SELECT
    strftime('%Y', date) AS year,
    model,
    confidence,

    COUNT(*) AS observations,

    SUM(is_exception) AS exceptions,

    ROUND(
        AVG(is_exception) * 100,
        2
    ) AS exception_rate_pct

FROM risk_backtest

GROUP BY year, model, confidence

ORDER BY year, confidence, model;

-- Query 3: Largest VaR Breaches
SELECT
    date,
    model,
    confidence,

    ROUND(realised_loss * 100, 2)
        AS realised_loss_pct,

    ROUND(var * 100, 2)
        AS var_pct,

    ROUND((realised_loss - var) * 100, 2)
        AS exceedance_pct

FROM risk_backtest

WHERE
    is_exception = 1
    AND model = 'normal'
    AND confidence = 99

ORDER BY (realised_loss - var) DESC, date

LIMIT 10;

-- Query 4: Model Disagreement
SELECT
    n.date,

    ROUND(n.realised_loss * 100, 2)
        AS realised_loss_pct,

    ROUND(n.var * 100, 2)
        AS normal_var_pct,

    ROUND(h.var * 100, 2)
        AS historical_var_pct

FROM risk_backtest AS n

JOIN risk_backtest AS h
    ON n.date = h.date
    AND n.confidence = h.confidence

WHERE
    n.model = 'normal'
    AND h.model = 'historical'
    AND n.confidence = 99
    AND n.is_exception = 1
    AND h.is_exception = 0

ORDER BY n.realised_loss DESC, n.date;

-- Query 5: Rolling Exception Monitoring
WITH rolling AS (

    SELECT
        date,
        model,
        confidence,

        COUNT(*) OVER risk_window AS observations,

        SUM(is_exception) OVER risk_window AS exceptions

    FROM risk_backtest

    WINDOW risk_window AS (
        PARTITION BY model, confidence
        ORDER BY date
        ROWS BETWEEN 249 PRECEDING AND CURRENT ROW
    )

)

SELECT
    date,
    model,
    confidence,
    observations,
    exceptions,

    1.0 * exceptions / observations AS exception_rate

FROM rolling

WHERE observations = 250

ORDER BY model, confidence, date;

-- Query 6: Exception Transition Analysis
WITH transitions AS (
    SELECT model, confidence, is_exception,
           LAG(is_exception) OVER (
               PARTITION BY model, confidence ORDER BY date
           ) AS previous_hit
    FROM risk_backtest
)
SELECT model, confidence,
       SUM(CASE WHEN previous_hit = 0 AND is_exception = 0 THEN 1 ELSE 0 END) AS n00,
       SUM(CASE WHEN previous_hit = 0 AND is_exception = 1 THEN 1 ELSE 0 END) AS n01,
       SUM(CASE WHEN previous_hit = 1 AND is_exception = 0 THEN 1 ELSE 0 END) AS n10,
       SUM(CASE WHEN previous_hit = 1 AND is_exception = 1 THEN 1 ELSE 0 END) AS n11
FROM transitions
WHERE previous_hit IS NOT NULL
GROUP BY model, confidence
ORDER BY confidence, model;