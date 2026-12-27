# core

Creates a ready to run Flutter app. The hooks also create the platform folders, install the packages and generate the code.

```sh
mason make core -o my_app
```

| Variable | Description | Default |
| --- | --- | --- |
| `name` | Project name; `My App` becomes the package `my_app` | `Sample` |
| `org` | Bundle id prefix | `com.example` |
| `description` | Project description | `A new Flutter project.` |
| `state_management` | `change_notifier`, `riverpod` or `bloc` | `change_notifier` |
| `platforms` | `android`, `ios` | both |
| `languages` | `en`, `tr` | both |
| `primary_color` | Hex color | `#4B87B9` |
| `font` | Google Fonts name | `Poppins` |

To skip the questions, pass the answers as JSON with `-c answers.json`.

The created app has its own README. See the [main README](../../README.md) for the full guide.
