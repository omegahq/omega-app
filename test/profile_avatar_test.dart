
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/profile/data/profile_repository.dart';
import 'package:omega_app/features/profile/domain/models.dart';

void main() {
  test('email and avatar survive the local profile roundtrip', () {
    const s = ProfileState(
      userName: 'Osama',
      email: 'osama@example.com',
      avatarPath: 'uid/avatar.jpg',
      avatarLocalPath: '/tmp/avatar.jpg',
    );
    final back = ProfileState.fromLocalJson(s.toLocalJson());
    expect(back.email, 'osama@example.com');
    expect(back.avatarPath, 'uid/avatar.jpg');
    expect(back.avatarLocalPath, '/tmp/avatar.jpg');
  });

  test('avatar fields are independent of the rest of copyWith', () {
    const s = ProfileState(userName: 'O', email: 'o@x.co');
    final withPhoto = s.copyWith(avatarPath: 'uid/avatar.jpg');
    expect(withPhoto.email, 'o@x.co');
    expect(withPhoto.userName, 'O');
    expect(withPhoto.avatarPath, 'uid/avatar.jpg');
    // Clearing drops both paths but keeps the rest.
    final cleared = withPhoto.copyWith(clearAvatar: true);
    expect(cleared.avatarPath, isNull);
    expect(cleared.email, 'o@x.co');
  });

  test('avatar storage calls no-op without a Supabase client', () async {
    final repo = ProfileRepository(null);
    expect(await repo.uploadAvatar(Uint8List(0)), isNull);
    expect(await repo.signedAvatarUrl('uid/avatar.jpg'), isNull);
    // saveProfile with no client must not throw (local mode).
    await repo.saveProfile(const ProfileState(email: 'a@b.co'));
    expect(repo.lastSaveError, isNull);
  });
}
