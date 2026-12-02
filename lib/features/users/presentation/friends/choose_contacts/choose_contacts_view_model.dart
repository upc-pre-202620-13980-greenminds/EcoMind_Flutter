import 'dart:async';

import 'package:ecomind_parents/features/users/application/search_users_use_case.dart';
import 'package:ecomind_parents/features/users/application/send_invitations_use_case.dart';
import 'package:ecomind_parents/features/users/domain/friendship.dart';
import 'package:ecomind_parents/features/users/domain/user_search_result.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/friends/choose_contacts/choose_contacts_state.dart';
import 'package:flutter/material.dart';

class ChooseContactsViewModel extends ChangeNotifier {
  // Time without typing before searching, so there is no request per letter
  static const Duration _searchDelay = Duration(milliseconds: 300);

  final SearchUsersUseCase searchUsers;
  final SendInvitationsUseCase sendInvitations;

  new({required this.searchUsers, required this.sendInvitations});

  ChooseContactsState _state = ChooseContactsState();
  ChooseContactsState get state => _state;

  Timer? _searchTimer;

  void onQueryChange(String query) {
    _state = _state.copyWith(query: query);
    notifyListeners();

    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, search);
  }

  // Also used by "Try again"
  Future<void> search() async {
    _searchTimer?.cancel();
    final query = _state.query;
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final results = await searchUsers.execute(query);
      if (query != _state.query) {
        return;
      }
      final selectedIds = _state.selected.map((user) => user.userId).toSet();
      // Friends and users with a pending request cannot be invited again
      final contacts = results
          .where(
            (user) =>
                user.relation == FriendRelation.none &&
                !selectedIds.contains(user.userId),
          )
          .toList();
      _state = _state.copyWith(contacts: contacts, isLoading: false);
    } on UsersException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.error);
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: UsersError.unknown,
      );
    }
    notifyListeners();
  }

  // A selected user goes up to "Selected"; unselected, back to the list
  void toggle(UserSearchResult user) {
    final isSelected = _state.selected.any(
      (item) => item.userId == user.userId,
    );
    if (isSelected) {
      _state = _state.copyWith(
        selected: _state.selected
            .where((item) => item.userId != user.userId)
            .toList(),
        contacts: [user, ..._state.contacts],
      );
    } else {
      _state = _state.copyWith(
        selected: [..._state.selected, user],
        contacts: _state.contacts
            .where((item) => item.userId != user.userId)
            .toList(),
      );
    }
    notifyListeners();
  }

  Future<void> sendSelected() async {
    if (_state.isSending || _state.selected.isEmpty) {
      return;
    }
    _state = _state.copyWith(isSending: true);
    notifyListeners();

    final result = await sendInvitations.execute(
      _state.selected.map((user) => user.userId).toList(),
    );
    if (result.failedUserIds.isEmpty) {
      _state = _state.copyWith(isSending: false, sent: result.sent);
    } else {
      // Only the users that failed stay selected, so "Send invitation" tries them again
      final error = result.firstError;
      _state = _state.copyWith(
        isSending: false,
        selected: _state.selected
            .where((user) => result.failedUserIds.contains(user.userId))
            .toList(),
        sendError: error is UsersException ? error.error : UsersError.unknown,
      );
    }
    notifyListeners();
  }

  // A search or the invitations can end after the screen was closed
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
