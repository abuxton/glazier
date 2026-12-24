import Foundation

// Glazier addition, not part of Noda.
// Stands in for Noda's AI folder, which is left out so that no network code is
// compiled in. It has only what BoardStore needs to build, and it does nothing.

public struct AISettings: Codable, Hashable, Sendable {
    public static let `default` = AISettings()
}

public struct AIGenerationRecord: Codable, Hashable, Sendable {
    public var prompt: String
    public var skillNames: [String]
    public var provider: String
    public var mermaidCode: String
}

public struct DiagramSkill: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var localizedName: String { name }
}

public struct CanvasPatchBatch: Sendable {
    public var summary: String?
}

public struct PatchApplyReport: Sendable {
    public var summary = ""
    public var appliedCount = 0
    public var createdIDs: [UUID] = []
    public var updatedIDs: [UUID] = []
}

public struct OfflineUnavailable: Error {}

public final class SkillLibrary: Sendable {
    public init() {}
    func loadAllSkills() -> [DiagramSkill] { [] }
    func saveSkill(_ skill: DiagramSkill) throws { throw OfflineUnavailable() }
    func deleteSkill(_ skill: DiagramSkill) throws { throw OfflineUnavailable() }
    func importSkillFile(from url: URL) throws -> DiagramSkill { throw OfflineUnavailable() }
}

enum AIDiagramService {
    struct Result: Sendable {
        var mermaidCode: String
        var providerUsed: String
    }

    static func explainDiagram(mermaid: String, settings: AISettings) async throws -> String {
        throw OfflineUnavailable()
    }

    static func expandNode(
        nodeLabel: String,
        contextMermaid: String,
        activeSkills: [DiagramSkill],
        settings: AISettings
    ) async throws -> Result {
        throw OfflineUnavailable()
    }
}

enum CanvasAIProtocol {
    struct Snapshot { func toPrettyJSON() -> String { "{}" } }

    static func apply(
        batch: CanvasPatchBatch,
        to document: inout BoardDocument,
        initialRefMap: [String: UUID]
    ) -> PatchApplyReport { PatchApplyReport() }

    static func buildSnapshot(for document: BoardDocument) -> (snapshot: Snapshot, Void) {
        (Snapshot(), ())
    }
}
