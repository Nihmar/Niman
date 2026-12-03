import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/ui/strings.dart';

/// What the builder cannot edit in a block, in plain words (#1415).
String draftIssueMessage(DraftIssue issue) => switch (issue) {
  DraftIssue.comment => AppStrings.diagramIssueComment,
  DraftIssue.directive => AppStrings.diagramIssueDirective,
  DraftIssue.frontMatter => AppStrings.diagramIssueFrontMatter,
  DraftIssue.styling => AppStrings.diagramIssueStyling,
  DraftIssue.interaction => AppStrings.diagramIssueInteraction,
  DraftIssue.subgraph => AppStrings.diagramIssueSubgraph,
  DraftIssue.block => AppStrings.diagramIssueBlock,
  DraftIssue.group => AppStrings.diagramIssueGroup,
  DraftIssue.activation => AppStrings.diagramIssueActivation,
  DraftIssue.autonumber => AppStrings.diagramIssueAutonumber,
  DraftIssue.metadata => AppStrings.diagramIssueMetadata,
  DraftIssue.shape => AppStrings.diagramIssueShape,
  DraftIssue.edge => AppStrings.diagramIssueEdge,
  DraftIssue.multiTarget => AppStrings.diagramIssueMultiTarget,
  DraftIssue.statements => AppStrings.diagramIssueStatements,
  DraftIssue.repeatedDefinition => AppStrings.diagramIssueRepeatedDefinition,
  DraftIssue.messageArrow => AppStrings.diagramIssueMessageArrow,
  DraftIssue.notePlacement => AppStrings.diagramIssueNotePlacement,
  DraftIssue.identifier => AppStrings.diagramIssueIdentifier,
  DraftIssue.value => AppStrings.diagramIssueValue,
  DraftIssue.unknownStatement => AppStrings.diagramIssueUnknownStatement,
  DraftIssue.syntaxError => AppStrings.diagramIssueSyntaxError,
  DraftIssue.wrongKind => AppStrings.diagramIssueWrongKind,
  DraftIssue.notEquivalent => AppStrings.diagramIssueNotEquivalent,
};
