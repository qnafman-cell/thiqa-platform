import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/account/domain/entities/account_name_update_result.dart';
import 'package:thiqa/features/account/domain/entities/user_profile.dart';
import 'package:thiqa/features/account/domain/repositories/account_repository.dart';
import 'package:thiqa/features/account/domain/usecases/get_user_profile.dart';
import 'package:thiqa/features/account/domain/usecases/update_display_name.dart';
import 'package:thiqa/features/account/presentation/bloc/account_bloc.dart';
import 'package:thiqa/features/account/presentation/bloc/account_event.dart';

class _AccountRepository implements AccountRepository {
  _AccountRepository(this.authDisplayNameSynced);

  final bool authDisplayNameSynced;
  String? savedName;

  UserProfile _profile(String name) => UserProfile(
        displayName: name,
        subtitle: 'user@example.test',
        initial: name.substring(0, 1),
        statusLabel: 'عضو',
        ratingsCount: '0',
        contributionRate: '—',
      );

  @override
  Future<UserProfile> getProfile({required bool isAdmin}) async =>
      _profile('Old Name');

  @override
  Future<AccountNameUpdateResult> updateDisplayName({
    required String name,
    required bool isAdmin,
  }) async {
    savedName = name;
    return AccountNameUpdateResult(
      profile: _profile(name),
      authDisplayNameSynced: authDisplayNameSynced,
    );
  }
}

void main() {
  test('saves a trimmed Arabic name and updates the account state', () async {
    final repository = _AccountRepository(true);
    final bloc = AccountBloc(
      getUserProfile: GetUserProfile(repository),
      updateDisplayName: UpdateDisplayName(repository),
    );
    addTearDown(bloc.close);

    final saved = bloc.stream.firstWhere(
      (state) => state.notice != null && !state.isSaving,
    );
    bloc.add(const AccountDisplayNameUpdateRequested(
      name: '  فاطمة المهدي  ',
      isAdmin: false,
    ));

    final state = await saved.timeout(const Duration(seconds: 1));
    expect(repository.savedName, 'فاطمة المهدي');
    expect(state.profile?.displayName, 'فاطمة المهدي');
    expect(state.notice?.text, 'تم تحديث اسم الحساب');
  });

  test('clearly reports partial success when Auth is not synchronized',
      () async {
    final repository = _AccountRepository(false);
    final bloc = AccountBloc(
      getUserProfile: GetUserProfile(repository),
      updateDisplayName: UpdateDisplayName(repository),
    );
    addTearDown(bloc.close);

    final saved = bloc.stream.firstWhere(
      (state) => state.notice != null && !state.isSaving,
    );
    bloc.add(const AccountDisplayNameUpdateRequested(
      name: 'New Name',
      isAdmin: false,
    ));

    final state = await saved.timeout(const Duration(seconds: 1));
    expect(state.profile?.displayName, 'New Name');
    expect(state.notice?.text, contains('تعذرت مزامنته'));
  });
}
