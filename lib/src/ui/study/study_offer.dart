import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/destination_offer.dart';
import 'package:niman/src/ui/strings.dart';

/// After a deck is made (#533, decision 1): offers, once, to show Study in
/// the navigation, where it starts hidden (see [offerDestination]).
Future<void> offerStudy(BuildContext context, LibrarySession session) =>
    offerDestination(
      context,
      session,
      name: 'study',
      key: 'study-offer',
      body: AppStrings.studyOfferBody,
      action: AppStrings.studyOfferAction,
    );
