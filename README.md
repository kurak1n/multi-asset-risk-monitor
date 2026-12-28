\# Multi-Asset Portfolio Risk Monitoring \& Model Validation



An independent quantitative risk management project

evaluating market risk, model performance and stress

exposure for a hypothetical $1 million portfolio.



\## Portfolio



| Asset class | Instrument | Weight |

|---|---|---:|

| US equities | SPY | 50% |

| US Treasury bonds | IEF | 30% |

| Gold | GLD | 20% |



Data period: January 2018 – December 2026.

Reported results are based on data through 24 December 2026.



\## Risk Report



\[View the full PDF risk report](outputs/risk\_report.pdf)



!\[Portfolio Risk Overview](figures/risk\_overview.png)



!\[Model Validation](figures/model\_validation.png)



\## Methodology



\- Historical and parametric Value at Risk (VaR)

\- Expected Shortfall (ES)

\- 95% and 99% confidence levels

\- Rolling 250-day estimation window

\- Out-of-sample backtesting

\- Exact binomial coverage tests

\- Quantile loss scoring

\- Portfolio variance decomposition

\- Historical and hypothetical stress testing

\- SQLite-based risk analytics



\## Key Results



The analysis evaluates 8,028 one-day-ahead risk

forecasts across 2,007 out-of-sample trading dates.



| Model | Confidence | Expected exceptions | Observed |

|---|---:|---:|---:|

| Historical | 95% | 100.35 | 108 |

| Parametric | 95% | 100.35 | 103 |

| Historical | 99% | 20.07 | 29 |

| Parametric | 99% | 20.07 | 49 |



Key findings:



\- US equities account for approximately 80% of

&#x20; portfolio variance despite a 50% capital allocation.

\- The normal VaR model underestimates extreme losses

&#x20; at the 99% confidence level.

\- Historical VaR achieves better tail-risk coverage

&#x20; and a lower quantile loss at 99%.

\- Five stress scenarios illustrate vulnerabilities

&#x20; to equity, interest-rate and joint market shocks.



\## SQL Integration



A relational SQLite risk database stores daily

portfolio losses and model forecasts.



SQL queries support model comparison, annual

exception analysis, extreme-loss identification

and model disagreement analysis.



SQL and Python backtesting results are cross-validated.



\## Technology



Python, pandas, NumPy, SciPy, Matplotlib, yfinance,

SQLite, SQL, Jupyter Notebook.



\## Reproducing the Analysis



Python version used: 3.14.3.



Install the dependencies:



```bash

python -m pip install -r requirements.txt

python -m pip install notebook

```



Launch Jupyter:



```bash

python -m notebook

```



Open `risk\_analysis.ipynb` and run all cells.



Market data is retrieved through yfinance. The database,

CSV outputs, visualisations and PDF risk report are

generated automatically. Internet access is required

for the initial data retrieval.



Historical results may vary slightly if the data

provider revises adjusted prices.



\## Limitations



The portfolio is hypothetical and assumes constant

weights, daily rebalancing and no transaction costs.



The models use a fixed estimation window and limited

extreme-tail observations. The coverage test assumes

independent exceptions, and the Expected Shortfall

diagnostics do not constitute formal ES validation.



This project is intended for educational and portfolio

demonstration purposes.

