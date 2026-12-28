# Multi-Asset Portfolio Risk Monitoring & Model Validation

A student quantitative finance project investigating
market risk, model performance and stress exposure
for a hypothetical $1 million multi-asset portfolio.

## Portfolio

| Asset class | Instrument | Weight |
|---|---|---:|
| US equities | SPY | 50% |
| US Treasury bonds | IEF | 30% |
| Gold | GLD | 20% |

Adjusted daily prices from 2 January 2018 to 24 December 2026.
The portfolio is rebalanced to target weights each trading day.

## Risk Report

[View the full PDF risk report](outputs/risk_report.pdf)

![Portfolio Risk Overview](figures/risk_overview.png)

![Model Validation](figures/model_validation.png)

![Model Robustness](figures/model_robustness.png)

## Methodology

- Historical and parametric VaR and Expected Shortfall
- 95% and 99% confidence levels
- Rolling estimation windows of 125, 250 and 500 days
- Out-of-sample backtesting
- Exact binomial coverage tests
- Christoffersen independence test
- Quantile loss scoring
- Portfolio variance decomposition
- Market period analysis
- Historical and hypothetical stress testing
- SQLite-based risk monitoring

## Key Results

The baseline analysis evaluates 8,028 one-day-ahead
VaR/ES forecast pairs across 2,007 out-of-sample dates.
Each forecast uses the prior 250 daily losses. A breach occurs
when realised loss strictly exceeds the forecast VaR.

The window sensitivity analysis compares 12 model
configurations across 1,757 common trading dates.

| Model | Confidence | Expected exceptions | Observed |
|---|---:|---:|---:|
| Historical | 95% | 100.35 | 108 |
| Parametric | 95% | 100.35 | 103 |
| Historical | 99% | 20.07 | 29 |
| Parametric | 99% | 20.07 | 49 |

### Main Findings

- US equities contribute approximately 80% of
  portfolio variance despite a 50% capital allocation.
- The normal VaR model exhibits substantial
  undercoverage at the 99% confidence level.
- Both baseline 99% models reject the independence
  hypothesis in separate, unadjusted 5% tests. Only three
  historical and four normal pairs of consecutive breaches
  drive the estimates of persistence, so interpret them cautiously.
- Window length affects exception frequency and
  quantile loss differently. At 99%, moving from 125 to 500 days
  reduced historical breaches from 42 to 26 on the common sample,
  while mean quantile loss rose from 3.10 to 3.41 basis points.
- Model performance deteriorates during selected
  periods of market stress.

## SQL Integration

A relational SQLite database stores realised portfolio
losses and model forecasts.

Six SQL queries support model comparison, annual
and rolling exception monitoring, extreme-loss
analysis, normal-only breaches at 99% and exception transitions.

SQL window functions and Python cross-validation
are used to verify the analytical results.

[View SQL queries](sql/risk_queries.sql)

## Technology

Python, pandas, NumPy, SciPy, Matplotlib, yfinance,
SQLite, SQL, Jupyter Notebook.

## Reproducing the Analysis

Python version used: 3.14.3.

```bash
python -m pip install -r requirements.txt
python -m pip install notebook
python -m notebook
```

Open `risk_analysis.ipynb` and run all cells.

Market data is retrieved through yfinance. Internet
access is required. For this fixed period the notebook checks
the date range and row count against the original download.
This detects lost rows but is not an independent exchange calendar check.

All figures, aggregate CSV files, the SQLite database
and the three-page PDF risk report are generated
automatically.

Historical results may vary slightly following
data provider revisions.

## Limitations

The portfolio is hypothetical and assumes constant
weights and no transaction costs.

The analysis is limited by the number of extreme
tail observations, assumptions underlying the
coverage tests and the asymptotic approximation
of the independence test.

Historical VaR uses the empirical inverse CDF. With 250 prior
losses, 99% VaR is the third-largest loss. Under continuous IID
losses, a new observation would exceed it with probability
3/251 (1.20%). The binomial reference is the nominal 1% target.
Overlapping windows and clustered breaches limit its interpretation.

Expected Shortfall diagnostics compare forecasts and realised
losses on each model’s own breach days. They are descriptive.
Hypothetical shocks are assumed ETF returns. The interest rate
scenario does not estimate sensitivity to a change in yields.

## References

Christoffersen, P. F. (1998). Evaluating Interval
Forecasts. International Economic Review, 39(4),
841–862.

[Original paper](https://users.ssc.wisc.edu/~behansen/718/Christoffersen1998.pdf)

## Development Note

This is an educational portfolio project developed
with AI assistance for implementation and documentation.