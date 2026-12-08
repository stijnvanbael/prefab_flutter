[← User guide](../user_guide.md)

# Known limitations

These are known gaps in the current pre-release. Each has a backlog task.

| Limitation | Workaround | Task |
|---|---|---|
| `scaffold` writes properties of type `object` and `array` into the model without `@Field`, so the generated screens do not show them | Write a class and a field widget by hand | PF-79 |
| `scaffold` on the document of a real Prefab service keeps the `Response` suffix in class names, turns `/<collection>/<field>/autocomplete` into an entity, writes a nested entity's parent twice and loses list filters other than equality | Rename and edit the scaffolded files | PF-89 |
| There is no navigation between top-level entities; each list is reached by its URL | Add your own menu or `NavigationBar` around the generated routes | PF-83 |
| Lists and detail screens show values with `toString()` (`true`, enum names, unformatted numbers and dates) | Use `@Field(displayBuilder: ...)` with your own display widget (see [custom widgets](field-widgets.md#custom-widgets-for-one-field)) | PF-85 |
