import '../../domain/entities/ai_analysis.dart';

class AiAnalysisModel extends AiAnalysis {
  const AiAnalysisModel({
    required super.id,
    required super.hasil,
    required super.modelDigunakan,
    required super.createdAt,
    super.totalTokens,
    super.waktuResponsMs,
  });

  factory AiAnalysisModel.fromJson(Map<String, dynamic> json) {
    return AiAnalysisModel(
      id: json['id'] as int,
      hasil: AnalysisDataModel.fromJson(json['hasil'] as Map<String, dynamic>),
      modelDigunakan: json['model_digunakan'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      totalTokens: json['total_tokens'] as int?,
      waktuResponsMs: json['waktu_respons_ms'] as int?,
    );
  }

  AiAnalysis toEntity() => AiAnalysis(
    id: id,
    hasil: hasil,
    modelDigunakan: modelDigunakan,
    createdAt: createdAt,
    totalTokens: totalTokens,
    waktuResponsMs: waktuResponsMs,
  );
}

class AnalysisDataModel extends AnalysisData {
  const AnalysisDataModel({
    required super.riskLevel,
    required super.riskScore,
    required super.keyFindings,
    required super.recommendations,
  });

  factory AnalysisDataModel.fromJson(Map<String, dynamic> json) {
    return AnalysisDataModel(
      riskLevel: json['risk_level'] as String,
      riskScore: json['risk_score'] as int,
      keyFindings: (json['key_findings'] as List)
          .map((e) => AnalysisFindingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendations: (json['recommendations'] as List)
          .map(
            (e) =>
                AnalysisRecommendationModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class AnalysisFindingModel extends AnalysisFinding {
  const AnalysisFindingModel({
    required super.category,
    required super.severity,
    required super.finding,
    required super.dataSource,
    required super.confidenceLevel,
  });

  factory AnalysisFindingModel.fromJson(Map<String, dynamic> json) {
    return AnalysisFindingModel(
      category: json['category'] as String,
      severity: json['severity'] as String,
      finding: json['finding'] as String,
      dataSource: json['data_source'] as String,
      confidenceLevel: json['confidence_level'] as String,
    );
  }
}

class AnalysisRecommendationModel extends AnalysisRecommendation {
  const AnalysisRecommendationModel({
    required super.priority,
    required super.action,
    required super.rationale,
    required super.dataBasis,
  });

  factory AnalysisRecommendationModel.fromJson(Map<String, dynamic> json) {
    return AnalysisRecommendationModel(
      priority: json['priority'] as String,
      action: json['action'] as String,
      rationale: json['rationale'] as String,
      dataBasis: json['data_basis'] as String,
    );
  }
}
