import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/destination_offer.dart';
import 'package:niman/src/ui/strings.dart';

/// Offers the Shelf in the navigation, where it starts hidden (#1523), as
/// Study is offered once a deck is made: after a catalog is added, or when the
/// library has its first book (`ShelfFirstBook`).
Future<void> offerShelf(BuildContext context, LibrarySession session) =>
    offerDestination(
      context,
      session,
      name: 'shelf',
      key: 'shelf-offer',
      body: AppStrings.shelfOfferBody,
      action: AppStrings.studyOfferAction,
    );
