#if canImport(MacroTesting)
  import CasePathsMacrosSupport
  import MacroTesting
  import SwiftSyntax
  import SwiftSyntaxMacroExpansion
  import SwiftSyntaxMacros
  import Testing

  @Suite(
    .macros([
      "CaseBindable": MacroSpec(
        type: CaseBindableMacro.self,
        conformances: ["CasePathable", "CasePathIterable", "CaseBindable"]
      ),
      "CasePathable": MacroSpec(
        type: CasePathableMacro.self,
        conformances: ["CasePathable", "CasePathIterable"]
      ),
      "Selection": MacroSpec(
        type: SelectionMacro.self,
        conformances: ["CasePathable", "CasePathIterable"]
      ),
      "ThirdParty": MacroSpec(
        type: ThirdPartyMacro.self,
        conformances: ["CasePathable", "CasePathIterable"]
      ),
    ])
  )
  struct CasePathsMacrosSupportTests {
    @Test func basics() {
      assertMacro {
        """
        @CaseBindable enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)
        }
        """
      } expansion: {
        #"""
        enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)

          public struct AllCasePaths: CasePaths.CasePathReflectable, Swift.Sendable, Swift.Sequence {
            public static func _case(for root: Foo) -> CasePaths.PartialCaseKeyPath<Foo> {
              if case .bar = root {
                return \.bar
              }
              if case .baz = root {
                return \.baz
              }
              if case .fizz = root {
                return \.fizz
              }
              return \.never
            }
            public var bar: CasePaths.AnyCasePath<Foo, Void> {
              ._$embed({
                  Foo.bar
                }) {
                guard case .bar = $0 else {
                  return nil
                }
                return ()
              }
            }
            public var baz: CasePaths.AnyCasePath<Foo, Int> {
              ._$embed(Foo.baz) {
                guard case let .baz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public var fizz: CasePaths.AnyCasePath<Foo, String> {
              ._$embed(Foo.fizz) {
                guard case let .fizz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public static var _allCaseKeyPaths: [CasePaths.PartialCaseKeyPath<Foo>] {
              var allCasePaths: [CasePaths.PartialCaseKeyPath<Foo>] = []
              allCasePaths.append(\.bar)
              allCasePaths.append(\.baz)
              allCasePaths.append(\.fizz)
              return allCasePaths
            }
            @available(*, deprecated, message: "Iterate over 'Array(Foo.allCasePaths)' instead")
            public func makeIterator() -> Swift.IndexingIterator<[CasePaths.PartialCaseKeyPath<Foo>]> {
              Self._allCaseKeyPaths.makeIterator()
            }
          }

          public static var allCasePaths: AllCasePaths {
            AllCasePaths()
          }

          public enum BindingEnumeration {
            case bar
            case baz(SwiftUI.Binding<Int>)
            case fizz(SwiftUI.Binding<String>)
          }
        }

        extension Foo: CasePathable, CasePathIterable, CaseBindable {
        }
        """#
      }
    }

    @Test func `with '@CasePathable'`() {
      assertMacro {
        """
        @CaseBindable @CasePathable enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)
        }
        """
      } expansion: {
        #"""
        enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)

          public enum BindingEnumeration {
            case bar
            case baz(SwiftUI.Binding<Int>)
            case fizz(SwiftUI.Binding<String>)
          }

          public struct AllCasePaths: CasePaths.CasePathReflectable, Swift.Sendable, Swift.Sequence {
            public static func _case(for root: Foo) -> CasePaths.PartialCaseKeyPath<Foo> {
              if case .bar = root {
                return \.bar
              }
              if case .baz = root {
                return \.baz
              }
              if case .fizz = root {
                return \.fizz
              }
              return \.never
            }
            public var bar: CasePaths.AnyCasePath<Foo, Void> {
              ._$embed({
                  Foo.bar
                }) {
                guard case .bar = $0 else {
                  return nil
                }
                return ()
              }
            }
            public var baz: CasePaths.AnyCasePath<Foo, Int> {
              ._$embed(Foo.baz) {
                guard case let .baz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public var fizz: CasePaths.AnyCasePath<Foo, String> {
              ._$embed(Foo.fizz) {
                guard case let .fizz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public static var _allCaseKeyPaths: [CasePaths.PartialCaseKeyPath<Foo>] {
              var allCasePaths: [CasePaths.PartialCaseKeyPath<Foo>] = []
              allCasePaths.append(\.bar)
              allCasePaths.append(\.baz)
              allCasePaths.append(\.fizz)
              return allCasePaths
            }
            @available(*, deprecated, message: "Iterate over 'Array(Foo.allCasePaths)' instead")
            public func makeIterator() -> Swift.IndexingIterator<[CasePaths.PartialCaseKeyPath<Foo>]> {
              Self._allCaseKeyPaths.makeIterator()
            }
          }

          public static var allCasePaths: AllCasePaths {
            AllCasePaths()
          }
        }

        extension Foo: CasePathable, CasePathIterable {
        }
        """#
      }
    }

    @Test
    func `multiple macros that expand @CasePathable without @CasePathable`() {
      assertMacro {
        """
        @CaseBindable 
        @Selection
        enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)
        }
        """
      } expansion: {
        #"""
        enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)

          public struct AllCasePaths: CasePaths.CasePathReflectable, Swift.Sendable, Swift.Sequence {
            public static func _case(for root: Foo) -> CasePaths.PartialCaseKeyPath<Foo> {
              if case .bar = root {
                return \.bar
              }
              if case .baz = root {
                return \.baz
              }
              if case .fizz = root {
                return \.fizz
              }
              return \.never
            }
            public var bar: CasePaths.AnyCasePath<Foo, Void> {
              ._$embed({
                  Foo.bar
                }) {
                guard case .bar = $0 else {
                  return nil
                }
                return ()
              }
            }
            public var baz: CasePaths.AnyCasePath<Foo, Int> {
              ._$embed(Foo.baz) {
                guard case let .baz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public var fizz: CasePaths.AnyCasePath<Foo, String> {
              ._$embed(Foo.fizz) {
                guard case let .fizz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public static var _allCaseKeyPaths: [CasePaths.PartialCaseKeyPath<Foo>] {
              var allCasePaths: [CasePaths.PartialCaseKeyPath<Foo>] = []
              allCasePaths.append(\.bar)
              allCasePaths.append(\.baz)
              allCasePaths.append(\.fizz)
              return allCasePaths
            }
            @available(*, deprecated, message: "Iterate over 'Array(Foo.allCasePaths)' instead")
            public func makeIterator() -> Swift.IndexingIterator<[CasePaths.PartialCaseKeyPath<Foo>]> {
              Self._allCaseKeyPaths.makeIterator()
            }
          }

          public static var allCasePaths: AllCasePaths {
            AllCasePaths()
          }

          public enum BindingEnumeration {
            case bar
            case baz(SwiftUI.Binding<Int>)
            case fizz(SwiftUI.Binding<String>)
          }
        }

        extension Foo: CasePathable, CasePathIterable, CaseBindable {
        }
        """#
      }
    }

    @Test
    func `multiple macros that expand @CasePathable with @CasePathable`() {
      assertMacro {
        """
        @CasePathable
        @CaseBindable 
        @Selection
        enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)
        }
        """
      } expansion: {
        #"""
        enum Foo {
          case bar
          case baz(Int)
          case fizz(buzz: String)

          public struct AllCasePaths: CasePaths.CasePathReflectable, Swift.Sendable, Swift.Sequence {
            public static func _case(for root: Foo) -> CasePaths.PartialCaseKeyPath<Foo> {
              if case .bar = root {
                return \.bar
              }
              if case .baz = root {
                return \.baz
              }
              if case .fizz = root {
                return \.fizz
              }
              return \.never
            }
            public var bar: CasePaths.AnyCasePath<Foo, Void> {
              ._$embed({
                  Foo.bar
                }) {
                guard case .bar = $0 else {
                  return nil
                }
                return ()
              }
            }
            public var baz: CasePaths.AnyCasePath<Foo, Int> {
              ._$embed(Foo.baz) {
                guard case let .baz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public var fizz: CasePaths.AnyCasePath<Foo, String> {
              ._$embed(Foo.fizz) {
                guard case let .fizz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public static var _allCaseKeyPaths: [CasePaths.PartialCaseKeyPath<Foo>] {
              var allCasePaths: [CasePaths.PartialCaseKeyPath<Foo>] = []
              allCasePaths.append(\.bar)
              allCasePaths.append(\.baz)
              allCasePaths.append(\.fizz)
              return allCasePaths
            }
            @available(*, deprecated, message: "Iterate over 'Array(Foo.allCasePaths)' instead")
            public func makeIterator() -> Swift.IndexingIterator<[CasePaths.PartialCaseKeyPath<Foo>]> {
              Self._allCaseKeyPaths.makeIterator()
            }
          }

          public static var allCasePaths: AllCasePaths {
            AllCasePaths()
          }

          public enum BindingEnumeration {
            case bar
            case baz(SwiftUI.Binding<Int>)
            case fizz(SwiftUI.Binding<String>)
          }
        }

        extension Foo: CasePathable, CasePathIterable {
        }
        """#
      }
    }

    @Test func `3rd party macros are allowed to expand case paths`() {
      assertMacro {
        """
        @ThirdParty
        enum Foo {
          case baz(Int)
        }
        """
      } expansion: {
        #"""
        enum Foo {
          case baz(Int)

          public struct AllCasePaths: CasePaths.CasePathReflectable, Swift.Sendable, Swift.Sequence {
            public static func _case(for root: Foo) -> CasePaths.PartialCaseKeyPath<Foo> {
              if case .baz = root {
                return \.baz
              }
              return \.never
            }
            public var baz: CasePaths.AnyCasePath<Foo, Int> {
              ._$embed(Foo.baz) {
                guard case let .baz(v0) = $0 else {
                  return nil
                }
                return v0
              }
            }
            public static var _allCaseKeyPaths: [CasePaths.PartialCaseKeyPath<Foo>] {
              var allCasePaths: [CasePaths.PartialCaseKeyPath<Foo>] = []
              allCasePaths.append(\.baz)
              return allCasePaths
            }
            @available(*, deprecated, message: "Iterate over 'Array(Foo.allCasePaths)' instead")
            public func makeIterator() -> Swift.IndexingIterator<[CasePaths.PartialCaseKeyPath<Foo>]> {
              Self._allCaseKeyPaths.makeIterator()
            }
          }

          public static var allCasePaths: AllCasePaths {
            AllCasePaths()
          }
        }

        extension Foo: CasePathable, CasePathIterable {
        }
        """#
      }
    }

    @Test func `qualified '@CasePaths.CasePathable' prevents duplicate expansion`() throws {
      let decl: DeclSyntax = """
        @CaseBindable @CasePaths.CasePathable enum Foo {
          case bar
          case baz(Int)
        }
        """
      let enumDecl = try #require(decl.as(EnumDeclSyntax.self))
      let attributes = enumDecl.attributes.compactMap { $0.as(AttributeSyntax.self) }
      #expect(attributes.count == 2)
      let caseBindable = attributes[0]
      let casePathable = attributes[1]
      let context = BasicMacroExpansionContext()

      let caseBindableMembers = try CasePathableMacro.expansion(
        of: caseBindable,
        providingMembersOf: enumDecl,
        in: context
      )
      let caseBindableExtensions = try CasePathableMacro.expansion(
        of: caseBindable,
        attachedTo: enumDecl,
        providingExtensionsOf: TypeSyntax("Foo"),
        conformingTo: [TypeSyntax("CasePathable"), TypeSyntax("CasePathIterable")],
        in: context
      )
      let casePathableMembers = try CasePathableMacro.expansion(
        of: casePathable,
        providingMembersOf: enumDecl,
        in: context
      )
      let casePathableExtensions = try CasePathableMacro.expansion(
        of: casePathable,
        attachedTo: enumDecl,
        providingExtensionsOf: TypeSyntax("Foo"),
        conformingTo: [TypeSyntax("CasePathable"), TypeSyntax("CasePathIterable")],
        in: context
      )

      #expect(caseBindableMembers.isEmpty)
      #expect(caseBindableExtensions.isEmpty)
      #expect(!casePathableMembers.isEmpty)
      #expect(casePathableExtensions.count == 1)
    }

    @Test func `multiple qualified macros that expand @CasePathable without @CasePathable`() throws
    {
      let decl: DeclSyntax = """
        @ModuleA.CaseBindable
        @ModuleB.Selection
        enum Foo {
          case bar
          case baz(Int)
        }
        """
      let enumDecl = try #require(decl.as(EnumDeclSyntax.self))
      let attributes = enumDecl.attributes.compactMap { $0.as(AttributeSyntax.self) }
      #expect(attributes.count == 2)
      let first = attributes[0]
      let second = attributes[1]
      let context = BasicMacroExpansionContext()

      let firstMembers = try CasePathableMacro.expansion(
        of: first,
        providingMembersOf: enumDecl,
        in: context
      )
      let firstExtensions = try CasePathableMacro.expansion(
        of: first,
        attachedTo: enumDecl,
        providingExtensionsOf: TypeSyntax("Foo"),
        conformingTo: [TypeSyntax("CasePathable"), TypeSyntax("CasePathIterable")],
        in: context
      )
      let secondMembers = try CasePathableMacro.expansion(
        of: second,
        providingMembersOf: enumDecl,
        in: context
      )
      let secondExtensions = try CasePathableMacro.expansion(
        of: second,
        attachedTo: enumDecl,
        providingExtensionsOf: TypeSyntax("Foo"),
        conformingTo: [TypeSyntax("CasePathable"), TypeSyntax("CasePathIterable")],
        in: context
      )

      #expect(!firstMembers.isEmpty)
      #expect(firstExtensions.count == 1)
      #expect(secondMembers.isEmpty)
      #expect(secondExtensions.isEmpty)
    }

    @Test func `multiple qualified macros with the same base name without @CasePathable`() throws {
      let decl: DeclSyntax = """
        @ModuleA.CaseBindable
        @ModuleB.CaseBindable
        enum Foo {
          case bar
        }
        """
      let enumDecl = try #require(decl.as(EnumDeclSyntax.self))
      let attributes = enumDecl.attributes.compactMap { $0.as(AttributeSyntax.self) }
      #expect(attributes.count == 2)
      let first = attributes[0]
      let second = attributes[1]
      let context = BasicMacroExpansionContext()

      let firstMembers = try CasePathableMacro.expansion(
        of: first,
        providingMembersOf: enumDecl,
        in: context
      )
      let firstExtensions = try CasePathableMacro.expansion(
        of: first,
        attachedTo: enumDecl,
        providingExtensionsOf: TypeSyntax("Foo"),
        conformingTo: [TypeSyntax("CasePathable"), TypeSyntax("CasePathIterable")],
        in: context
      )
      let secondMembers = try CasePathableMacro.expansion(
        of: second,
        providingMembersOf: enumDecl,
        in: context
      )
      let secondExtensions = try CasePathableMacro.expansion(
        of: second,
        attachedTo: enumDecl,
        providingExtensionsOf: TypeSyntax("Foo"),
        conformingTo: [TypeSyntax("CasePathable"), TypeSyntax("CasePathIterable")],
        in: context
      )

      #expect(!firstMembers.isEmpty)
      #expect(firstExtensions.count == 1)
      #expect(secondMembers.isEmpty)
      #expect(secondExtensions.isEmpty)
    }
  }

  private enum SelectionMacro: ExtensionMacro, MemberMacro {
    static func expansion(
      of node: AttributeSyntax,
      attachedTo declaration: some DeclGroupSyntax,
      providingExtensionsOf type: some TypeSyntaxProtocol,
      conformingTo protocols: [TypeSyntax],
      in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
      try CasePathableMacro.expansion(
        of: node,
        attachedTo: declaration,
        providingExtensionsOf: type,
        conformingTo: protocols,
        in: context
      )
    }
    static func expansion(
      of node: AttributeSyntax,
      providingMembersOf declaration: some DeclGroupSyntax,
      conformingTo protocols: [TypeSyntax],
      in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
      try CasePathableMacro.expansion(
        of: node,
        providingMembersOf: declaration,
        in: context
      )
    }
  }

  private enum CaseBindableMacro: MemberMacro, ExtensionMacro {
    static func expansion(
      of node: AttributeSyntax,
      attachedTo declaration: some DeclGroupSyntax,
      providingExtensionsOf type: some TypeSyntaxProtocol,
      conformingTo protocols: [TypeSyntax],
      in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
      try CasePathableMacro.expansion(
        of: node,
        attachedTo: declaration,
        providingExtensionsOf: type,
        conformingTo: protocols,
        in: context
      )
    }

    static func expansion(
      of node: AttributeSyntax,
      providingMembersOf declaration: some DeclGroupSyntax,
      conformingTo protocols: [TypeSyntax],
      in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
      var decls = try CasePathableMacro.expansion(
        of: node,
        providingMembersOf: declaration,
        in: context
      )
      guard let enumDecl = declaration.as(EnumDeclSyntax.self) else { return decls }
      let elements = enumDecl.memberBlock.members
        .flatMap { $0.decl.as(EnumCaseDeclSyntax.self)?.elements ?? [] }
      let cases = elements.map { element -> String in
        let hasPayload = element.parameterClause.map { !$0.parameters.isEmpty } ?? false
        guard hasPayload else { return "case \(element.name.text)" }
        let type = CasePathableMacro.valueType(for: element)
        return "case \(element.name.text)(SwiftUI.Binding<\(type)>)"
      }
      decls.append(
        """
        public enum BindingEnumeration {
        \(raw: cases.joined(separator: "\n"))
        }
        """
      )
      return decls
    }
  }

  private enum ThirdPartyMacro: ExtensionMacro, MemberMacro {
    static func expansion(
      of node: AttributeSyntax,
      attachedTo declaration: some DeclGroupSyntax,
      providingExtensionsOf type: some TypeSyntaxProtocol,
      conformingTo protocols: [TypeSyntax],
      in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
      try CasePathableMacro.expansion(
        of: node,
        attachedTo: declaration,
        providingExtensionsOf: type,
        conformingTo: protocols,
        in: context
      )
    }
    static func expansion(
      of node: AttributeSyntax,
      providingMembersOf declaration: some DeclGroupSyntax,
      conformingTo protocols: [TypeSyntax],
      in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
      try CasePathableMacro.expansion(
        of: node,
        providingMembersOf: declaration,
        in: context
      )
    }
  }
#endif
