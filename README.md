# Walmart Sales Forecasting

Forecast weekly sales for Walmart stores using historical data, store metadata, and economic indicators with machine learning.

---

## Executive Summary

- Built an **end-to-end forecasting pipeline** combining **SQL feature engineering** and **Python Random Forest modeling**.  
- Generated **lag features** (`sales_lag_1`, `sales_lag_4`) and **4-week rolling averages** to capture temporal sales patterns.  
- Random Forest improved performance over a strong baseline (previous week’s sales) by **~7% MAE and 13% RMSE**.  
- Feature importance analysis highlights that **lag and rolling features drive predictions**, providing business-relevant insights.  

---

## Technologies & Libraries

- **SQL** – Data cleaning, joining, and feature engineering  
- **Python** – Core programming  
- **Pandas & NumPy** – Data manipulation  
- **Matplotlib & Seaborn** – Visualization  
- **Scikit-learn** – Random Forest regression, model evaluation  

---

## Dataset

- **Source:** Walmart historical sales, store metadata, and external features  
- **Files:**  
  - `stores.csv` – Store type and size  
  - `train.csv` – Weekly sales by store and department  
  - `features.csv` – Temperature, fuel price, CPI, unemployment, markdowns, holidays  
- **Feature Engineering:**  
  - Lag features: previous week (`sales_lag_1`) and 4-week lag (`sales_lag_4`)  
  - Rolling average: 4-week rolling average (`rolling_4wk_avg`)  
  - Store metadata: type, size  
  - Economic indicators: CPI, unemployment, fuel price, temperature, holiday flags  

---

## Modeling Approach

1. **Data Preprocessing**  
   - Sort by store, department, and date  
   - Encode categorical variables and boolean holiday flags  
   - Drop rows with missing rolling averages  

2. **Train/Test Split**  
   - Chronological split to respect time-series:  
     - Training: before `2012-06-01`  
     - Testing: after `2012-06-01`  

3. **Baseline Model**  
   - Predict previous week’s sales (`sales_lag_1`)  
   - Evaluate with **MAE** and **RMSE**  

4. **Random Forest Model**  
   - Train on all numeric features  
   - Evaluate against baseline  

5. **Feature Importance**  
   - Identify key drivers of sales predictions  

6. **Prediction Visualization**  
   - Compare Actual, Baseline, and Random Forest predictions  
   - Highlights early under/overestimation and later stabilization  

---

## Key Results

| Model           | MAE      | RMSE     |
|-----------------|----------|----------|
| Baseline        | 1542.2   | 3477.7   |
| Random Forest   | 1429.5   | 3030.5   |

- **Best Model:** Random Forest  
- **Improvement over Baseline:** MAE ~7%, RMSE ~13%  
- Lag and rolling features are the most important predictors  

---

## Insights

- Early predictions may under/overestimate due to limited historical lag data  
- Model stabilizes as sufficient sales history becomes available  
- Feature importance confirms that **temporal features drive forecast accuracy**  

---

## Limitations

- Random Forest cannot extrapolate beyond observed sales trends  
- Economic and promotion features are static and may not capture all seasonal trends  
- Model performance varies across stores/departments with limited historical data  

---

## Next Steps

- Experiment with **XGBoost** or **LightGBM** for potentially better performance  
- Add **additional temporal features** such as month, week-of-year, or holiday proximity  
- Explore **multi-step forecasting** to predict multiple weeks ahead  

## Data Reproducibility

Due to GitHub file size limits, raw and processed datasets are not included.

To reproduce the modeling dataset:
1. Download the Walmart datasets and load them into PostgreSQL.
2. Run the SQL scripts in `/sql/` to generate the feature table.
3. Export the result as `walmart_model_data.csv` into `data/processed/`.
4. Run the notebooks in `/notebooks/` for modeling and evaluation.

