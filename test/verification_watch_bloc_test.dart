import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/core/errors/failures.dart';
import 'package:thiqa/features/verification/domain/entities/entity.dart';
import 'package:thiqa/features/verification/domain/entities/evidence.dart';
import 'package:thiqa/features/verification/domain/entities/vote_type.dart';
import 'package:thiqa/features/verification/domain/repositories/verification_repository.dart';
import 'package:thiqa/features/verification/domain/usecases/get_entity_vote.dart';
import 'package:thiqa/features/verification/domain/usecases/get_evidence.dart';
import 'package:thiqa/features/verification/domain/usecases/get_watched_entities.dart';
import 'package:thiqa/features/verification/domain/usecases/search_entity.dart';
import 'package:thiqa/features/verification/domain/usecases/set_entity_vote.dart';
import 'package:thiqa/features/verification/domain/usecases/set_watched_entity.dart';
import 'package:thiqa/features/verification/presentation/bloc/verification_bloc.dart';
import 'package:thiqa/features/verification/presentation/bloc/verification_event.dart';
import 'package:thiqa/features/verification/presentation/bloc/verification_state.dart';

class _VerificationRepository implements VerificationRepository {
  Future<Set<String>> Function()? loadWatches;
  final updates = <(String, bool)>[];
  bool failUpdate = false;

  @override
  Future<List<Entity>> getEntities() async => const [];

  @override
  Future<Entity> searchEntity(String query) async => const Entity(
        'Entity',
        'wallet',
        EntityStatus.unknown,
        null,
        0,
        '—',
      );

  @override
  Future<List<Evidence>> getEvidence(Entity entity) async => const [];

  @override
  Future<Set<String>> getWatchedEntities() =>
      loadWatches?.call() ?? Future.value(const {});

  @override
  Future<void> setWatchedEntity(String entityId, bool watched) async {
    if (failUpdate) throw const NetworkFailure('offline');
    updates.add((entityId, watched));
  }

  @override
  Future<VoteType?> getVote(String entityId) async => null;

  @override
  Future<void> setVote(String entityId, VoteType vote) async {}
}

VerificationBloc _createBloc(_VerificationRepository repository) =>
    VerificationBloc(
      searchEntity: SearchEntity(repository),
      getEvidence: GetEvidence(repository),
      getWatchedEntities: GetWatchedEntities(repository),
      setWatchedEntity: SetWatchedEntity(repository),
      getEntityVote: GetEntityVote(repository),
      setEntityVote: SetEntityVote(repository),
    );

void main() {
  test('restores persisted watch state and exposes loading', () async {
    final repository = _VerificationRepository();
    final completer = Completer<Set<String>>();
    repository.loadWatches = () => completer.future;
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    final loading = bloc.stream.firstWhere(
      (state) => state.watchListStatus == WatchListStatus.loading,
    );
    bloc.add(const VerificationWatchListRequested());
    await loading.timeout(const Duration(seconds: 1));

    final restored = bloc.stream.firstWhere(
      (state) =>
          state.watchListStatus == WatchListStatus.success &&
          state.watched.contains('entity-1'),
    );
    completer.complete({'entity-1'});
    expect(
      (await restored.timeout(const Duration(seconds: 1))).watched,
      {'entity-1'},
    );
  });

  test('retains the last state and exposes a retryable load failure', () async {
    final repository = _VerificationRepository()
      ..loadWatches = () => Future.error(const NetworkFailure('offline'));
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    final failed = bloc.stream.firstWhere(
      (state) => state.watchListStatus == WatchListStatus.failure,
    );
    bloc.add(const VerificationWatchListRequested());

    final state = await failed.timeout(const Duration(seconds: 1));
    expect(state.watched, isEmpty);
    expect(state.watchListError, 'offline');
    expect(state.notice?.text, 'offline');
  });

  test('unwatching updates state only after the repository succeeds', () async {
    final repository = _VerificationRepository()
      ..loadWatches = () => Future.value({'entity-1'});
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    final restored = bloc.stream.firstWhere(
      (state) => state.watchListStatus == WatchListStatus.success,
    );
    bloc.add(const VerificationWatchListRequested());
    await restored.timeout(const Duration(seconds: 1));

    final unwatched = bloc.stream.firstWhere(
      (state) =>
          state.watchListStatus == WatchListStatus.success &&
          !state.watched.contains('entity-1'),
    );
    bloc.add(const VerificationWatchToggled('entity-1'));

    expect(
      (await unwatched.timeout(const Duration(seconds: 1))).watched,
      isEmpty,
    );
    expect(repository.updates, [('entity-1', false)]);
  });

  test('keeps the active state when unwatching fails', () async {
    final repository = _VerificationRepository();
    repository.loadWatches = () => Future.value({'entity-1'});
    repository.failUpdate = true;
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    final restored = bloc.stream.firstWhere(
      (state) => state.watchListStatus == WatchListStatus.success,
    );
    bloc.add(const VerificationWatchListRequested());
    await restored.timeout(const Duration(seconds: 1));

    final failure = bloc.stream.firstWhere(
      (state) => state.notice?.text == 'offline',
    );
    bloc.add(const VerificationWatchToggled('entity-1'));

    final state = await failure.timeout(const Duration(seconds: 1));
    expect(state.watched, {'entity-1'});
    expect(repository.updates, isEmpty);
  });
}
