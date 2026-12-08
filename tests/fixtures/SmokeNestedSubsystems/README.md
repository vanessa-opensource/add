# Native regression for nested SmokeCommonModules selections

Fixture and regression suite are isolated here. Product seam: existing managed `ЗагрузчикФайла.Загрузить` and `xddTestRunner.ВыполнитьТесты`, with real configuration metadata and native settings. No private-method calls or source assertions.

`cf` is a disposable managed configuration. Create a new owned file IB, load/update from these files, then run Enterprise with `/C СоздатьАдминистратора` once to create its `Admin`. Do not load this fixture into an existing/shared IB. `FixtureBootstrapServerCall` exists only for that bootstrap and is included in the default/global selection oracle.

Metadata layout:

- `A`: `RootServer`
- `A.B`: `NestedServer`
- `A.B.C`: `ChildServer`, `SharedServer`
- `A.B.C.E`: `DeepServer`, `SharedServer`
- `A.B.D`: `SiblingServer`, `SharedServer`
- root `B`: `ForeignServer`

`A.B.*` means all descendants of `A.B`, excluding its own content: exactly `ChildServer,SharedServer,DeepServer,SiblingServer`, each once. The independent literal oracle rejects parent/foreign modules and duplicates. Exact `A.B` must execute `NestedServer`, even when root `B` exists. An invalid parent must produce the existing addressed subsystem failure. Simple root, deeper exact, default/global wildcard, overlap and exclusions also execute through the native runner.

Build `Tests_SmokeCommonModules.epf` from its normal product XML and this suite from `Тесты_SmokeNestedSubsystems/Тесты_SmokeNestedSubsystems.xml`, using the same source-built runner/plugins. Supply native `xddConfig` JSON:

```json
{"SmokeNestedRegression":{"Target":"<absolute producer EPF>","EvidenceDirectory":"<fresh owned report directory>"}}
```

Run this suite with normal `xddRun ЗагрузчикФайла`, native JUnit generator, explicit ADD exit file, workspaceRoot pointing at the fresh framework build, and xddShutdown. The outer suite must contain exactly 16 passing cases, no skips/errors, and both platform and ADD exits must be zero. Each case also writes its profile, native discovery tree and native execution result into a unique directory. Successful empty discovery is rejected; the exact exclusion case still executes the subsystem fact. The invalid-path case expects one addressed native failure and zero native errors/skips.

TDD evidence for campaign notebook-loop-20261029 is outside the repository under its owned `subsysfix` directory: `exact-red-green-proof.json`, `wildcard-red-green-proof.json`, `evidence.json`, native command/exit logs and actual JUnit/native trees. The first fixture had only `A.B -> NestedServer` and no root `B`; its source snapshot is preserved there. Tests were compiled on 8.3.23.1912. BSL LS 0.20.0-ra.2 emits CommonModuleInvalidType for seven English-named fixture server modules; native compilation and the actual English smoke policy pass. No diagnostics were suppressed.

Follow-up P2 cases require addressed native subsystem failures for `Ghost.*` and for `A.Ghost.B.*` mixed with valid root `B`. Missing wildcard selectors must not disappear into empty/successful discovery. Both are expected native failures inside passing outer regression cases.

Continuation coverage: `A.B.C,A.B.D` must register exactly three distinct module facts (`ChildServer`, `SharedServer`, `SiblingServer`) and two subsystem facts. Two fresh public loader/runner calls must preserve the same native module order; no XML ordering is assumed. `Ghost.*,A.Ghost.B.*,B` must preserve three distinct subsystem facts and two addressed native failures while executing `ForeignServer`. The same 16 behavioral expectations execute in managed form or ordinary object context. The ordinary object registrations are inactive in managed mode.

The stock ordinary runner UI currently fails before discovery in xddTestRunner.ObjectModule:187. The fixture-only ordinary entrypoint (`cf/Ext/OrdinaryApplicationModule.bsl`) uses existing public runner initialization (`НовыеНастройкиПродукта` with its documented `КешПлагины`), native fileloader and kernel execution, with no core/Form.bin edits. It requires actual `/RunModeOrdinaryApplication` and `/C "SmokeNestedOrdinary|<absolute input JSON>"`. It asserts the actual run mode, saves `context.json`, outer tree/result, native JUnit and `add.exit`, then terminates the session. Bootstrap errors write `bootstrap-error.json` and `bootstrap.exit=2`, never a successful test marker.

Bootstrap input has `Runner`, `Suite`, `Profile`, `ReportDirectory`, and `Plugins` (an array of `Name` and `Path` for the same verified fresh framework files; `Name` is the native metadata identifier, not a guessed filename). `Profile` contains the same `SmokeNestedRegression` configuration shown above. The entrypoint initializes the public settings structure with the actual source-built plugin objects; it does not substitute a managed call for an ordinary producer. `outer-tree.json` and each case tree/result provide the native evidence.

Accepted continuation evidence is stored outside the repository under `subsysfix/continuation/evidence.json`; failed UI/bootstrap and the first unsupported XML-order test assumption remain separate artifacts. Static before/after: no new product Error/Warning; fixture retains seven CommonModuleInvalidType and adds two UsingHardcodePath diagnostics on dynamically joined exit-marker paths (no suppressions).
