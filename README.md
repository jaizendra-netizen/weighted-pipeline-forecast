# weighted-pipeline-forecast

A small Ruby library and command-line tool for a [sales forecast](https://www.onegtmlab.dev/glossary/sales-forecast) from your open deals:
each deal counts at the probability of its stage, and with a quota it also reports pipeline coverage and the gap. The stage
probabilities are a table you set. Offline, no dependencies. Built by [OneGTMLab](https://www.onegtmlab.dev/glossary/sales-forecast) (GTM engineering for B2B teams).

```bash
gem install weighted-pipeline-forecast
```

```csv
deal,amount,stage
a,10000,discovery
b,20000,proposal
c,50000,commit
```

```bash
weighted-pipeline-forecast deals.csv --quota 100000
# discovery      1 deals        10000 open x 10% =         1000
# proposal       1 deals        20000 open x 40% =         8000
# commit         1 deals        50000 open x 90% =        45000
# open pipeline 80000, weighted forecast 54000
# pipeline coverage 0.8x, forecast gap to quota 46000
```

Default stages are discovery 10%, proposal 40%, negotiation 70%, commit 90%; pass `--stages name=0.2,name=0.6` to use your own.
Stages not in the table are listed and not counted. See the [sales forecast glossary entry](https://www.onegtmlab.dev/glossary/sales-forecast).

## Test

```bash
ruby test/run.rb
```
