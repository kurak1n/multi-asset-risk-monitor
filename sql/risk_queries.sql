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

ORDER BY exceedance_pct DESC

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

ORDER BY n.realised_loss DESC;