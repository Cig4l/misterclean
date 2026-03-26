import '../../domain/entities/cat.dart';
import '../models/cat_model.dart';

class CatMapper {
  static Cat toDomain(CatModel model) {
    // ! 1.1.1. S — Single Responsibility Principle (SRP) / Curly's Law
    if (model.name.length < 2) {
      throw FormatException('Cat name too short: ${model.name}');
    }
    return Cat(
      id: model.id,
      name: model.name,
      origin: model.origin,
      // ! 1.1.1. S — Single Responsibility Principle (SRP) / Curly's Law
      // la transfo uppercase est une logique métier => la mettre dans l'entité
      nameUpperCase: model.name.toUpperCase(),
    );
  }

  static List<Cat> toDomainList(List<CatModel> models) {
    return models.map(toDomain).toList();
  }
}
