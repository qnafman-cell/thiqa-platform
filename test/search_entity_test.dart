import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/verification/data/datasources/verification_local_data_source.dart';
import 'package:thiqa/features/verification/data/repositories/verification_repository_impl.dart';
import 'package:thiqa/features/verification/domain/entities/entity.dart';
import 'package:thiqa/features/verification/domain/usecases/get_evidence.dart';
import 'package:thiqa/features/verification/domain/usecases/search_entity.dart';

void main() {
  const repository = VerificationRepositoryImpl(VerificationLocalDataSource());
  const searchEntity = SearchEntity(repository);
  const getEvidence = GetEvidence(repository);

  test('SearchEntity returns the matching entity', () async {
    final entity = await searchEntity('777');
    expect(entity.status, EntityStatus.limited);
  });

  test('SearchEntity returns an unknown entity when nothing matches', () async {
    final entity = await searchEntity('zzz');
    expect(entity.status, EntityStatus.unknown);
    expect(entity.name, 'zzz');
  });

  test('GetEvidence returns two items for entities with several reports', () async {
    final entity = await searchEntity('اليمن');
    final evidence = await getEvidence(entity);
    expect(evidence.length, 2);
  });
}
