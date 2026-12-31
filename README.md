# Smart grid energy management

A medium-voltage feeder with 157 real customers, a large solar plant, one battery and some load that can wait a few hours. The program forecasts load and sun a day ahead, plans the battery and the flexible load every hour, and checks what that does to cost, to the transformer and to the voltage along the line. Everything runs in simulation on two years of measured data.

| One year (2014), hour by hour | Cost, k€ | Saved, k€ | Highest import, kW | Energy over the 17 MW limit, MWh | Hours over it |
|---|---|---|---|---|---|
| Solar only | 14,356 | | 18,599 | 119.9 | 229 |
| Battery follows the tariff | 14,006 | 350 | 18,599 | 119.9 | 229 |
| Planning, last week's values as forecast | 13,774 | 582 | 17,860 | 1.4 | 4 |
| Planning, linear forecast | 13,771 | 585 | 17,822 | 0.9 | 3 |
| **Planning, boosted trees** | **13,768** | **588** | **17,144** | **0.1** | **1** |
| Planning, perfect forecast | 13,757 | 599 | 15,415 | 0.0 | 0 |
| Boosted trees, battery only | 13,921 | 435 | 17,479 | 3.3 | 19 |
| Boosted trees, flexible load only | 14,187 | 168 | 17,145 | 0.4 | 5 |

![Three hard days](results/days.png)

## What the numbers say

- **Planning matters more than the battery itself.** A battery that simply follows the tariff saves money but leaves every overload in place. The same battery with a plan removes 99.9 % of the overloaded energy.
- **A better forecast hardly changes the bill.** Going from "same as last week" to the best model is worth 6 k€ a year out of 588. It shows in the peak: 17,860 kW against 17,144.
- **Letting 8 % of the load wait up to four hours** is worth about as much for the transformer as the 12 MWh battery, but less than half as much money.
- **Voltage was never the problem here.** The far end stays between 0.97 and 1.00 of nominal in every case. Line losses go up slightly with planning, from 1,038 to 1,113 MWh, because the battery moves extra energy.

## Forecasts

Trained on 2013, tested on 2014. Mean error 1, 6 and 24 hours ahead:

| | Load, % of mean load | Solar, % of panel power |
|---|---|---|
| Last week / yesterday | 3.8, 3.8, 3.8 | 3.2, 3.2, 3.2 |
| Linear regression | 1.2, 2.3, 2.8 | 1.1, 2.6, 2.7 |
| Boosted trees | 1.2, 2.2, 2.7 | 1.1, 2.5, 3.0 |
| Neural network | 2.5, 3.4, 3.5 | 2.1, 2.9, 3.0 |

The neural network is the worst of the three trained models. One year of data is little for it. It is left in for comparison and is not used for planning.

![Forecast error](results/forecast.png)

## How it works

1. `forecast_feeder` predicts load and sun for the next 24 hours from past values, the calendar and the sun's position.
2. `plan_day` solves a linear program: buy, sell, charge, discharge, delay load and bring it back, at the lowest cost. The cost includes battery wear, a payment for delayed load, the monthly charge on the highest import, and a penalty above the transformer limit.
3. Only the first hour is carried out. If the forecast was wrong, the battery corrects it inside that hour. Then everything is planned again.
4. `feeder_voltage` solves the voltages along the eight sections of the 15 kV line.

## Checks

`run_tests` trains a small model and checks, among other things:

- changing the future does not change a forecast,
- energy balances in every hour, and all delayed load comes back within four hours,
- the plan gives the same peak as a separately written program solved with another algorithm,
- voltages and losses agree with the full nodal equations (difference below 1e-11 of nominal voltage).

## Run it

MATLAB R2019b with the Optimization, Statistics and Machine Learning, and Deep Learning toolboxes.

```matlab
run_tests          % about 1 min
study_forecast     % trains and compares the forecasts, about 2 min
run_study          % the full table, about 15 min
```

## Limits

- The load is measured. The solar plant is calculated from weather reanalysis data (not from a real plant), and its size, the battery, the line and the flexible share are my choices.
- The tariff is illustrative, in the style of Portuguese business tariffs. Costs are for comparing strategies, not for a business case. The purchase price of the battery is not included.
- The control step is one hour. The correction inside the hour assumes the battery sees the hourly average; faster load changes are not modelled.
- The penalty for exceeding the transformer limit steers the plan but is not part of the cost in the table.

## Data and licence

- Load: [ElectricityLoadDiagrams20112014](https://archive.ics.uci.edu/dataset/321/electricityloaddiagrams20112014), UCI Machine Learning Repository, CC BY 4.0. `prepare_data.py` sums 157 customers into one feeder.
- Weather: [Open-Meteo](https://open-meteo.com), CC BY 4.0, for Lisbon.
- Code: MIT.

The idea comes from the MathWorks Challenge Projects list (project 250). This is an independent implementation.
