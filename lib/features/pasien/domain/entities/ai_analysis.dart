import 'package:equatable/equatable.dart';

/// AI Analysis Finding entity.
class AnalysisFinding extends Equatable {
  const AnalysisFinding({
    required this.category,
    required this.severity,
    required this.finding,
    required this.dataSource,
    required this.confidenceLevel,
  });

  /// Category of the finding.
  final String category;

  /// Severity level (low, moderate, high).
  final String severity;

  /// The finding description.
  final String finding;

  /// Source of the data (e.g., Anamnesis, Diagnosis).
  final String dataSource;

  /// Confidence level of the AI.
  final String confidenceLevel;

  @override
  List<Object?> get props => [
    category,
    severity,
    finding,
    dataSource,
    confidenceLevel,
  ];
}

/// AI Analysis Recommendation entity.
class AnalysisRecommendation extends Equatable {
  const AnalysisRecommendation({
    required this.priority,
    required this.action,
    required this.rationale,
    required this.dataBasis,
  });

  /// Priority level (low, medium, high).
  final String priority;

  /// Recommended action.
  final String action;

  /// Rationale behind the recommendation.
  final String rationale;

  /// Basis for the recommendation (e.g., berdasarkan_fakta).
  final String dataBasis;

  @override
  List<Object?> get props => [priority, action, rationale, dataBasis];
}

/// AI Analysis Result Data entity.
class AnalysisData extends Equatable {
  const AnalysisData({
    required this.riskLevel,
    required this.riskScore,
    required this.keyFindings,
    required this.recommendations,
  });

  /// Overall risk level (LOW, MODERATE, HIGH).
  final String riskLevel;

  /// Risk score (0-100).
  final int riskScore;

  /// List of key findings.
  final List<AnalysisFinding> keyFindings;

  /// List of recommendations.
  final List<AnalysisRecommendation> recommendations;

  @override
  List<Object?> get props => [
    riskLevel,
    riskScore,
    keyFindings,
    recommendations,
  ];
}

/// Root AI Analysis Model entity.
class AiAnalysis extends Equatable {
  const AiAnalysis({
    required this.id,
    required this.hasil,
    required this.modelDigunakan,
    required this.createdAt,
    this.totalTokens,
    this.waktuResponsMs,
  });

  /// Analysis ID.
  final int id;

  /// The actual analysis result data.
  final AnalysisData hasil;

  /// AI Model used (e.g., gpt-4o).
  final String modelDigunakan;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Total tokens used (optional).
  final int? totalTokens;

  /// Response time in milliseconds (optional).
  final int? waktuResponsMs;

  @override
  List<Object?> get props => [
    id,
    hasil,
    modelDigunakan,
    createdAt,
    totalTokens,
    waktuResponsMs,
  ];
}
