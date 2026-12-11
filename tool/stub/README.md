# Settings write-path stub

`settings_stub.py` is an in-memory stub of the routes the settings sections
write to, written to the contract in the API inventory:

- `GET/PUT /pos/tax-settings`
- `GET/POST /pos/taxes`, `PUT/DELETE /pos/taxes/{id}`
- `GET/PUT /pos/restaurant`
- `GET/PUT /platform/receipt-settings`

Run it with `python3 tool/stub/settings_stub.py` (port 8777), then
`flutter test test/settings_write_test.dart`.

It proves the request shape, the repository calls and the reload. It does not
prove the live server: only a real write on pos.icodet.net can do that.

Note: `flutter test` in this container fails before the test runs, because the
package's native assets (sqlite3_flutter_libs -> cnativeapi) need `libxi` and
the build hook cannot find it. The test itself is ready; it needs a machine with
the desktop libs, or the same loop driven through the app against the stub.
