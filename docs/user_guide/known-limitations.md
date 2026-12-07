[← User guide](../user_guide.md)

# Known limitations

These are known gaps in the current pre-release. Each has a backlog task.

| Limitation | Workaround | Task |
|---|---|---|
| Detail screens do not link to the lists of nested child entities; reach them by URL (`/products/1/reviews`) or add your own link | Navigate with `context.push` | PF-35 |
| `scaffold` writes properties of type `object` and `array` into the model without `@Field`, so the generated screens do not show them | Write a class and a field widget by hand | PF-79 |
| The OpenAPI derivation of `scaffold` follows the documented Prefab conventions; it has not been checked against the document of a running Prefab service, so entity names, paging and operation paths may need adjusting | Edit the scaffolded files | PF-78 |
| A URL with an id that does not parse (`/products/abc`) throws instead of showing the not-found state | None; generated links always use valid ids | PF-81 |
| There is no navigation between top-level entities; each list is reached by its URL | Add your own menu or `NavigationBar` around the generated routes | PF-83 |
| Lists and detail screens show values with `toString()` (`true`, enum names, unformatted numbers and dates) | Use `@Field(displayBuilder: ...)` with your own display widget (see [custom widgets](field-widgets.md#custom-widgets-for-one-field)) | PF-85 |
