/// What the sync server's screens say of failures and roles.
library;

import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/ui/strings.dart';

/// [error] in the user's words.
String serverErrorText(Object error) => switch (error) {
  ServerFailure(offline: true) => AppStrings.srvErrorOffline,
  ServerFailure(:final code) => switch (code) {
    'unauthorized' || 'no-account' => AppStrings.srvErrorNoAccount,
    'link-gone' => AppStrings.srvErrorLinkGone,
    'wrong-code' || 'expired' => AppStrings.srvErrorWrongCode,
    'unknown-identity' => AppStrings.srvErrorWrongRecovery,
    'already-set-up' => AppStrings.srvErrorAlreadySetUp,
    'already-member' => AppStrings.srvErrorAlreadyIn,
    'last-owner' => AppStrings.srvErrorLastOwner,
    'creating-refused' => AppStrings.srvErrorCreating,
    'full' => AppStrings.srvErrorFull,
    'shared-already' => AppStrings.srvErrorSharedAlready,
    'forbidden' || 'read-only' => AppStrings.srvErrorRights,
    'other-version' => AppStrings.srvErrorVersion,
    'not-a-niman-server' || 'not-found' => AppStrings.srvErrorNotAServer,
    _ => AppStrings.srvErrorOther(code),
  },
  _ => AppStrings.srvErrorOther('$error'),
};

/// The name of [role].
String serverRoleLabel(ServerRole role) => switch (role) {
  ServerRole.owner => AppStrings.srvRoleOwner,
  ServerRole.editor => AppStrings.srvRoleEditor,
  ServerRole.reader => AppStrings.srvRoleReader,
};
