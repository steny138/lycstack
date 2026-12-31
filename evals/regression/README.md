# Regression cases

These cases score the same with and without the plugin, so they cannot show what a skill changes. They only catch a skill that breaks a behavior the model already gets right.

`bash scripts/eval.sh` skips this folder. Run the cases here when a change touches the behavior they check:

```bash
bash scripts/eval.sh 'regression/*'
```

A case moves here when it scores 1.00 both with and without the plugin, over at least 6 runs each. On 2026-12-30 and 2026-12-31, each of these scored 1.00 in all 6 runs with the plugin and all 6 without.
