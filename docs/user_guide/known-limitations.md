[← User guide](../user_guide.md)

# Known limitations

These are known gaps in the current pre-release. Each has a backlog task.

| Limitation | Workaround | Task |
|---|---|---|
| An object (an embedded class such as the `Address` of a supplier) and a list of objects or numbers are shown in the detail screen but cannot be edited in the forms; the edit screen keeps the stored value | Write a field widget by hand (`FormOptions(builder: ...)`, see [custom widgets](field-widgets.md#custom-widgets-for-one-field)) | PF-90 |
| A string that holds the id of another entity (a Prefab `Reference<T>`) is a plain text field: no picker, no link to the target; `scaffold` only notes the probable references | Use `@Field(form: FormOptions(builder: ...), displayBuilder: ...)` with your own picker | PF-91 |
| `scaffold` on the document of a real Prefab service keeps the `Response` suffix in class names, turns `/<collection>/<field>/autocomplete` into an entity, writes a nested entity's parent twice and loses list filters other than equality | Rename and edit the scaffolded files | PF-89 |
| Lists and detail screens show values with `toString()` (`true`, enum names, unformatted numbers and dates) | Use `@Field(displayBuilder: ...)` with your own display widget (see [custom widgets](field-widgets.md#custom-widgets-for-one-field)) | PF-85 |
