## [Unreleased]

## [2.3.1] - 2026-12-27

* Detect type variables used only once as a parameter type in `RBS/Lint/UnusedOverloadTypeParams` and `RBSInline/Lint/UnusedOverloadTypeParams` by @ksss
  * `[T < _ToInt] (T) -> void` is autocorrected to `(_ToInt) -> void`, and `[T] (T) -> void` to `(top) -> void`.
  * Unused type variables are also autocorrected. `[T] () -> void` becomes `() -> void`.
  * The autocorrection is unsafe, because the type variable may be a sign of a mistake such as a missing `-> T`. Use `-A` to run it.

## [2.3.0] - 2026-12-26

* Add `RBS/Style/NumberedArgName` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/169
  * It replaces the `rbs.no_arg` rule of goodcheck, removed in https://github.com/ruby/rbs/pull/3344
* Add `RBS/Lint/ConfusingOptionalSymbol` and `RBSInline/Lint/ConfusingOptionalSymbol` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/174
  * `:sym ?` is hard to tell from a typo of `:sym?`. It asks you to check which one you meant, and suggests `:sym | nil` for the optional type.
* Add `RBS/Lint/DuplicateParameterName` and `RBSInline/Lint/DuplicateParameterName` by @ksss
  * `(Integer data, String data)` is likely a typo of another name.
* Add `RBS/Style/SetterReturnType` and `RBSInline/Style/SetterReturnType` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/178
  * `obj.name = value` always evaluates to `value`, so the return type of a setter method is not used. It asks you to write `void`.
  * `RBS/Style/SetterReturnType` is `Enabled: pending`, because existing signatures often return the assigned value. Use `NewCops: enable` to enable it now.
* Make `RBS/*` cops fast on sources with non-ASCII characters by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/176
  * Cops use the tokens of the whole file instead of searching the source by character offset or lexing each definition again.
  * `RBS/Layout/SpaceBeforeColon` and `RBS/Layout/SpaceBeforeOverload` no longer mistake a `:` or `|` in a quoted method name, an annotation or a comment for the separator.
* Make `RBS/Layout/ExtraSpacing` fast on large files by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/177
* Require rbs 4.1 or later by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/181
  * Some cops did not work with rbs 4.0. For example, `RBSInline/*` cops raised `NoMethodError`.

## [2.2.0] - 2026-09-28

* Mark all `RBSInline/*` cops as `Enabled: pending` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/164
  * They will be enabled by default in v3.0.0. Use `NewCops: enable` to enable them now.
* Add `RBSInline` department for RBS inline annotations in Ruby files by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/159
  * `RBSInline/Lint/Syntax`
  * `RBSInline/Lint/UnusedAnnotation`
* Replace crc32 cache with `ObjectSpace::WeakKeyMap` and drop `zlib` dependency by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/160
* Add `RBSInline/Style` department by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/161
  * `RBSInline/Style/BlockReturnBoolish`
  * `RBSInline/Style/ClassWithSingleton`
  * `RBSInline/Style/ClassicType`
  * `RBSInline/Style/DuplicatedType`
  * `RBSInline/Style/EmptyArgument`
  * `RBSInline/Style/InitializeReturnType`
  * `RBSInline/Style/InstanceWithInstance`
  * `RBSInline/Style/OptionalNil`
  * `RBSInline/Style/RedundantParentheses`
  * `RBSInline/Style/TrueFalse`
* Drop steep by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/162
* Add `RBSInline/Lint` cops sharing implementation with `RBS/Lint` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/163
  * `RBSInline/Lint/AmbiguousKeywordArgumentKey`
  * `RBSInline/Lint/DuplicateOverload`
  * `RBSInline/Lint/LiteralIntersection`
  * `RBSInline/Lint/NewReturnsVoid`
  * `RBSInline/Lint/RestKeywordHash`
  * `RBSInline/Lint/UnusedOverloadTypeParams`

## [2.1.0] - 2026-09-27

* Drop support for Ruby v3.2 by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/153
* [RBS/Layout/IndentationWidth] Support `Width` option by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/157

## [2.0.0] - 2026-03-27

* Support rbs v4 by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/145
* Drop `RBS/Lint/WillSyntaxError` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/145

## [1.9.1] - 2026-02-10

* [RBS/Layout/OverloadIndentation] Fix false positive by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/141
* [RBS/Layout/EmptyLinesAroundOverloads] Fix false positive by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/142
* [RBS/Layout/SpaceBeforeOverload] Support `...` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/143

## [1.9.0] - 2026-01-14

* Add cop `RBS/Layout/AnnotationIndentation` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/124
* Fix bug when multi annotation by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/125
* [RBS/Layout/SpaceAroundOperators] Support type params by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/126
* Support new Cops by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/129
* [RBS/Layout/CommentIndentation] Fix false positive by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/136
* Use ruby v4 by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/137

## [1.8.0] - 2025-06-26

* Add task for update dependencies by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/110
* Should melt down Gemfile.lock by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/111
* Dynamically generate document URLs by version by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/114
* Add new cop `RBS/Lint/ImplicitlyReturnsNil` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/115
* [RBS/Lint/DuplicateOverload] Ignore the difference of return type. by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/116
* Add `RBS/Lint/DuplicateAnnotation` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/117
* Fix message by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/118

## [1.7.0] - 2025-05-18

* Add `RBS/Lint/RestKeywordHash` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/102
* Support documentation URL for department by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/103
* Refine documentation by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/104
* Add RBS/Layout/EmptyLineBetweenDeclarations by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/105
* [RBS/Layout/EmptyLineBetweenDeclarations] Short fix by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/106

## [1.6.0] - 2025-04-25

* [RBS::Style::TrueFalse] More support decls by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/97
* [RBS/Style/OptionalNil] More support decls by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/98
* [RBS/Style/DuplicatedType] More support decls by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/100

## [1.5.0] - 2025-03-23

* Pluginfy RuboCop on RBS by @ydah in https://github.com/ksss/rubocop-on-rbs/pull/88
* Drop support for ruby v3.1 by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/90
* Fix RuboCop RakeTask plugin assignment in README by @ydah in https://github.com/ksss/rubocop-on-rbs/pull/92

## [1.4.2] - 2025-02-23

* [RBS/Style/ClassWithSingleton] Digging into each types by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/84
* [RBS/Style/InstanceWithInstance] Digging into each types by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/83

## [1.4.1] - 2025-02-23

* Default type params allows void by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/82

## [1.4.0] - 2025-02-23

* Bundle update by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/71
* Improve will syntax error by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/73
* [RBS/Lint/WillSyntaxError] Support Proc self_type by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/74
* Add RBS/Lint/NewReturnsVoid by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/79
* Bundle update by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/80
* Enabled pending cops by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/81
* Use Ruby 3.4 on CI by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/72

## [1.3.0] - 2024-12-24

* Add RBS/Lint/AmbiguousKeywordArgumentKey by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/51
* Fix false positive for TopLevel* by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/52
* Support `RBS::AST::Members::Var` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/53
* [RBS/Layout/SpaceAroundOperators] Support other declarations by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/54
* Support other declarations by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/55
* Use 3.4.0-rc1 by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/56
* Add RBS/Lint/UselessTypeAliasTypeParams by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/57
* Use "Unused" instead of "Useless" as much as possible. by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/58
* Check config/default.yml on CI by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/59
* Use "Unused" instead of "Useless" as much as possible. by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/60
* Add RBS/Layout/SpaceAfterComma by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/61
* Add RBS/Style/InstanceWithInstance by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/62
* Introduce rbs-inline by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/63
* Reimplement RBS/Style/InstanceWithInstance  by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/64
* Add RBS/Style/ClassWithSingleton by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/65

## [1.2.0] - 2024-11-18

* Fix false positive when oneline class by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/41
* Add RBS/Lint/TopLevelTypeAlias by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/46
* Add RBS/Lint/TopLevelInterface by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/47
* [RBS/Lint/TopLevelTypeAlias] Fix false positive by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/48
* Bundle update by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/49

## [1.1.0] - 2024-10-01

* Add RBS/Layout/EmptyLinesAroundAccessModifier by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/39
* Fix error when same line with `RBS/Layout/EndAlignment` by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/40

## [1.0.0] - 2024-09-17

* Add RBS/Layout/EmptyLines by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/35
* Fix doc for EmptyLinesAroundOverloads by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/36
* Add Layout/EmptyLinesAround{Class,Module}Body by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/37
* Add RBS/Layout/EmptyLinesAroundInterfaceBody by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/38

## [0.9.0] - 2024-08-07

* Fix error if includes multibyte characters by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/31

## [0.8.0] - 2024-08-06

* Fix use of argument in upper_bound by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/24
* Security update by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/29

## [0.7.0] - 2024-06-27

* Add RBS/Lint/AmbiguousOperatorPrecedence by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/22
* Add RBS/Lint/UselessAccessModifier by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/23

## [0.6.0] - 2024-06-18

* Fixed problems interfering with other Cop by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/20

## [0.5.0] - 2024-06-17

* Fix destructive change by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/17
* Introduce cache by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/18
* Fix bug for EmptyArgument by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/19

## [0.4.0] - 2024-06-14

* Split RuboCop task by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/6
* Ignore when return untyped by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/7
* Split task for steep by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/8
* Add Style/EmptyArgument by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/9
* Allow return variable only to use by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/10
* Remove Style/MergeUntyped by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/11
* Remove Lint/TypeParamsArity by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/12
* Regenerate docs by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/13
* Add RBS/Layout/SpaceAroundOperators by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/14
* Add RBS/Style/RedundantParentheses by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/15
* Add RBS/Lint/LiteralIntersection by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/16

## [0.3.0] - 2024-06-11

* Implement RedundantOverloadTypeParams instead of UselessOverloadTypeParams by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/1
* Introduce RBS/Lint/DuplicateOverload by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/2
* Fix typo by @ydah in https://github.com/ksss/rubocop-on-rbs/pull/3
* Remove unnecessary Exclude settings in  .rubocop.yml by @ydah in https://github.com/ksss/rubocop-on-rbs/pull/4
* Generate docs for cop by @ksss in https://github.com/ksss/rubocop-on-rbs/pull/5

## [0.1.0] - 2024-05-15

- Initial release
