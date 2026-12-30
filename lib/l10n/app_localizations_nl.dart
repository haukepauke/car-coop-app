// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Car Coop';

  @override
  String get navBookings => 'Agenda';

  @override
  String get navBookingsShort => 'Agenda';

  @override
  String get navTrips => 'Ritten';

  @override
  String get navTripsShort => 'Ritten';

  @override
  String get navExpenses => 'Uitgaven';

  @override
  String get navExpensesShort => 'Uitgaven';

  @override
  String get navPayments => 'Betalingen';

  @override
  String get navPaymentsShort => 'Betalen';

  @override
  String get navMessages => 'Berichten';

  @override
  String get navMessagesShort => 'Bericht';

  @override
  String get navParking => 'Parkeren';

  @override
  String get navParkingShort => 'Parkeren';

  @override
  String get signIn => 'Inloggen';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get registerNewAccount => 'Nieuw account registreren';

  @override
  String get changeServerUrl => 'Server-URL wijzigen';

  @override
  String get email => 'E-mail';

  @override
  String get emailRequired => 'E-mail is verplicht';

  @override
  String get password => 'Wachtwoord';

  @override
  String get passwordRequired => 'Wachtwoord is verplicht';

  @override
  String get invalidCredentials => 'E-mail of wachtwoord is onjuist.';

  @override
  String get setupSubtitle =>
      'Voer de URL van uw Car Coop server in om te beginnen.';

  @override
  String get setupUrlRequired => 'Voer een URL in';

  @override
  String get setupUrlInvalid => 'URL moet beginnen met http of https';

  @override
  String get setupContinue => 'Doorgaan';

  @override
  String get settings => 'Instellingen';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get settingsThemeSystem => 'Systeem';

  @override
  String get settingsThemeLight => 'Licht';

  @override
  String get settingsThemeDark => 'Donker';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsServerUrl => 'Server-URL';

  @override
  String get settingsSave => 'Opslaan';

  @override
  String get settingsServerUrlUpdated => 'Server-URL bijgewerkt';

  @override
  String get settingsQuickActions => 'Snelle acties standaard tonen';

  @override
  String get settingsSwitchCar => 'Auto wisselen';

  @override
  String get selectCar => 'Selecteer een auto';

  @override
  String get noCarMember => 'Je bent nog geen lid van een autodeel groep.';

  @override
  String get goToWebsite => 'Naar car-coop.net';

  @override
  String get bookingsTitle => 'Reserveringen';

  @override
  String get noBookings => 'Nog geen reserveringen';

  @override
  String get newBooking => 'Nieuwe reservering';

  @override
  String get editBooking => 'Reservering bewerken';

  @override
  String get bookingTitle => 'Titel';

  @override
  String get bookingTitleOptional => 'Titel (optioneel)';

  @override
  String get bookingDescription => 'Beschrijving (optioneel)';

  @override
  String get bookingStatus => 'Status';

  @override
  String get bookingStatusFixed => 'Vast!';

  @override
  String get bookingStatusMaybe => 'Misschien?';

  @override
  String get bookingSelectStatus => 'Selecteer een status';

  @override
  String get bookingStartDate => 'Startdatum';

  @override
  String get bookingEndDate => 'Einddatum';

  @override
  String get bookingStartTime => 'Starttijd';

  @override
  String get bookingEndTime => 'Eindtijd';

  @override
  String get bookingSelectStartEnd => 'Selecteer start- en eindtijd';

  @override
  String get bookingSelectUser => 'Selecteer een gebruiker';

  @override
  String get carUnavailable => 'Auto niet beschikbaar';

  @override
  String get bookingsCalendar => 'Kalender';

  @override
  String get bookingsList => 'Lijst';

  @override
  String get bookingCreate => 'Aanmaken';

  @override
  String get bookingUpdate => 'Bijwerken';

  @override
  String get deleteBooking => 'Reservering verwijderen';

  @override
  String get deleteBookingConfirm => 'Deze reservering verwijderen?';

  @override
  String get tripsTitle => 'Ritten';

  @override
  String get noTrips => 'Nog geen ritten';

  @override
  String get newTrip => 'Nieuwe rit';

  @override
  String get editTrip => 'Rit bewerken';

  @override
  String get tripStartMileage => 'Beginkilometerstand';

  @override
  String get tripEndMileage => 'Eindkilometerstand';

  @override
  String get tripEndMileageLocked => 'Niet bewerkbaar — latere ritten aanwezig';

  @override
  String get tripStartTime => 'Starttijd';

  @override
  String get tripEndTime => 'Eindtijd (optioneel)';

  @override
  String get tripType => 'Type';

  @override
  String get tripTypeVacation => 'Vakantie';

  @override
  String get tripTypeTransport => 'Transport';

  @override
  String get tripTypeOther => 'Overig';

  @override
  String get tripTypeServiceFree => 'Service (gratis)';

  @override
  String get tripTypeOtherFree => 'Overig (gratis)';

  @override
  String get tripTypePlaceholderFree => 'Tijdelijke aanduiding (gratis)';

  @override
  String get tripComment => 'Opmerking (optioneel)';

  @override
  String get tripUsers => 'Gebruikers';

  @override
  String get tripDriver => 'Bestuurder';

  @override
  String get tripMultipleDrivers => 'Meerdere';

  @override
  String get tripDistance => 'Afstand';

  @override
  String get tripCosts => 'Kosten';

  @override
  String get tripStart => 'Start';

  @override
  String get tripEnd => 'Einde';

  @override
  String get tripSaved => 'Rit opgeslagen!';

  @override
  String get tripRecorded => 'Rit opgeslagen';

  @override
  String get tripBackToList => 'Terug naar ritten';

  @override
  String get deleteTrip => 'Rit verwijderen';

  @override
  String get deleteTripConfirm => 'Deze rit verwijderen?';

  @override
  String get expensesTitle => 'Uitgaven';

  @override
  String get noExpenses => 'Nog geen uitgaven';

  @override
  String get newExpense => 'Nieuwe uitgave';

  @override
  String get editExpense => 'Uitgave bewerken';

  @override
  String get expenseName => 'Naam';

  @override
  String get expenseNameRequired => 'Naam is verplicht';

  @override
  String get expenseAmount => 'Bedrag (€)';

  @override
  String get expenseTypeFuel => 'Brandstof';

  @override
  String get expenseTypeCharging => 'Laden';

  @override
  String get expenseTypeService => 'Werkplaats/Service';

  @override
  String get expenseTypeOther => 'Overig';

  @override
  String get deleteExpense => 'Uitgave verwijderen';

  @override
  String get deleteExpenseConfirm => 'Deze uitgave verwijderen?';

  @override
  String get commonBy => 'door';

  @override
  String get paymentsTitle => 'Betalingen';

  @override
  String get noPayments => 'Nog geen betalingen';

  @override
  String get newPayment => 'Nieuwe betaling';

  @override
  String get editPayment => 'Betaling bewerken';

  @override
  String get paymentType => 'Betalingstype';

  @override
  String get paymentTypeCash => 'Contant';

  @override
  String get paymentTypePaypal => 'PayPal';

  @override
  String get paymentTypeBankTransfer => 'Bankoverschrijving';

  @override
  String get paymentTypeOther => 'Overig';

  @override
  String get paymentFrom => 'Van';

  @override
  String get paymentTo => 'Aan';

  @override
  String get paymentSelectPaidBy => 'Wie heeft betaald?';

  @override
  String get paymentSelectRecipient => 'Selecteer ontvanger';

  @override
  String get paymentSenderReceiverMustDiffer =>
      'Verzender en ontvanger moeten verschillende gebruikers zijn';

  @override
  String get deletePayment => 'Betaling verwijderen';

  @override
  String get deletePaymentConfirm => 'Deze betaling verwijderen?';

  @override
  String get messagesTitle => 'Berichten';

  @override
  String get noMessages => 'Nog geen berichten';

  @override
  String get newMessage => 'Nieuw bericht';

  @override
  String get messageContent => 'Bericht';

  @override
  String get messageWriteHint => 'Schrijf een bericht...';

  @override
  String get messageContentRequired => 'Berichtinhoud is vereist';

  @override
  String get messageMaxPhotos => 'Maximaal 4 foto\'s';

  @override
  String messageAddPhotoCount(int count) {
    return 'Foto toevoegen ($count/4)';
  }

  @override
  String get messagePost => 'Plaatsen';

  @override
  String get messageAddPhoto => 'Foto toevoegen';

  @override
  String get loadMore => 'Meer laden';

  @override
  String get parkingTitle => 'Parkeren';

  @override
  String get setParking => 'Parkeerlocatie instellen';

  @override
  String get parkingSaved => 'Parkeerlocatie opgeslagen!';

  @override
  String get navigateToVehicle => 'Navigeer naar voertuig';

  @override
  String get locationPermissionRequired => 'Locatietoestemming vereist';

  @override
  String get couldNotOpenNav => 'Navigatie-app kon niet worden geopend';

  @override
  String get quickActionsTitle => 'Snelle acties';

  @override
  String get handbookTitle => 'Handboek';

  @override
  String handbookLastUpdated(Object date) {
    return 'Laatst bijgewerkt: $date';
  }

  @override
  String get handbookAttachments => 'Bijlagen';

  @override
  String get handbookNotAvailable =>
      'Er is nog geen handboek voor deze auto gemaakt.';

  @override
  String get findVehicle => 'Voertuig vinden';

  @override
  String get startTrip => 'Rit starten';

  @override
  String get addExpense => 'Uitgave toevoegen';

  @override
  String get parkCar => 'Auto parkeren';

  @override
  String get finishTrip => 'Rit beëindigen';

  @override
  String mileageCheck(int mileage) {
    return 'Staat de kilometerteller op $mileage?';
  }

  @override
  String get tempTripNotice =>
      'O jee! Het lijkt erop dat iemand vergeten is de laatste rit toe te voegen. We maken nu een plaatsaanduidingsrit aan zodat kilometerstand en logboek weer overeenkomen. De groep moet uitzoeken waarom dit verschil bestaat.';

  @override
  String get tripPlaceholderComment => 'Ontbrekende rit. Moet besproken worden';

  @override
  String get haveNiceTrip => 'Goede rit!';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String get date => 'Datum';

  @override
  String get user => 'Gebruiker';

  @override
  String get selectUser => 'Selecteer een gebruiker';

  @override
  String get amountRequired => 'Bedrag is vereist';

  @override
  String get amountMustBeGreaterThanZero => 'Bedrag moet groter zijn dan 0';

  @override
  String get create => 'Aanmaken';

  @override
  String get update => 'Bijwerken';

  @override
  String get notSet => 'Niet ingesteld';

  @override
  String get noCarSelected => 'Geen auto geselecteerd';

  @override
  String get retry => 'Opnieuw';

  @override
  String get cancel => 'Annuleren';

  @override
  String get ok => 'OK';

  @override
  String get delete => 'Verwijderen';

  @override
  String get confirm => 'Bevestigen';

  @override
  String get pleaseSelectStartTime => 'Selecteer een starttijd';

  @override
  String get pleaseSelectEndTime => 'Selecteer een eindtijd';

  @override
  String get enterWholeNumber => 'Voer een geheel getal in';

  @override
  String get enterValidNumber => 'Voer een geldig getal in';

  @override
  String get tripSelectAtLeastOneUser => 'Selecteer ten minste één gebruiker';

  @override
  String get tripEndMileageMustExceedStart =>
      'De eindkilometerstand moet groter zijn dan de startkilometerstand';

  @override
  String get tripEndDateMustNotBeBeforeStart =>
      'De einddatum moet op of na de startdatum liggen';

  @override
  String get tripDatesCannotBeInFuture =>
      'Ritdatums mogen niet in de toekomst liggen';

  @override
  String tripStartDateMustNotBeBeforePreviousEnd(Object date) {
    return 'De startdatum mag niet vóór het einde van de vorige rit op $date liggen';
  }

  @override
  String get board_system_trip_added =>
      '<strong>%user%</strong> heeft een nieuwe rit toegevoegd met <strong>%car%</strong>.';

  @override
  String get board_system_booking_added =>
      '<strong>%user%</strong> heeft een nieuwe reservering toegevoegd voor <strong>%car%</strong> (<em>%start%</em> – <em>%end%</em>).';

  @override
  String get board_system_booking_updated =>
      '<strong>%user%</strong> heeft een reservering voor <strong>%car%</strong> bijgewerkt.';

  @override
  String get board_system_booking_deleted =>
      '<strong>%user%</strong> heeft een reservering voor <strong>%car%</strong> verwijderd: <em>%title%</em> (%start% – %end%).';

  @override
  String get board_system_payment_added =>
      '<strong>%from%</strong> heeft een betaling gestuurd naar <strong>%to%</strong> voor <strong>%car%</strong>.';

  @override
  String get board_system_invitation_created =>
      '<strong>%user%</strong> heeft <em>%email%</em> uitgenodigd om lid te worden van <strong>%car%</strong>.';

  @override
  String get board_system_invitation_accepted =>
      '<strong>%user%</strong> is lid geworden van <strong>%car%</strong>.';

  @override
  String get board_system_user_removed =>
      '<strong>%user%</strong> heeft <strong>%car%</strong> verlaten of is verwijderd.';

  @override
  String get board_system_price_per_unit_changed =>
      'De prijs per eenheid voor groep <strong>%group%</strong> in <strong>%car%</strong> is gewijzigd van %old_price% € naar <strong>%new_price% €</strong>.';

  @override
  String get board_system_milestone_100k =>
      '<strong>%car%</strong> heeft zojuist <strong>100.000 %unit%</strong> bereikt! De kilometerteller heeft nu zes cijfers: een historisch moment.';

  @override
  String get board_system_milestone_200k =>
      '<strong>%car%</strong> gaat voorbij <strong>200.000 %unit%</strong>! Dat is ongeveer vijf rondjes om de evenaar van de aarde.';

  @override
  String get board_system_milestone_300k =>
      '<strong>%car%</strong> bereikt <strong>300.000 %unit%</strong>! Je had tot de maan en een flink stuk terug kunnen rijden.';

  @override
  String get board_system_milestone_400k =>
      '<strong>%car%</strong> passeert <strong>400.000 %unit%</strong>! Dat is de afstand naar de maan, afgelegd op vier wielen.';

  @override
  String get board_system_milestone_500k =>
      'EEN HALF MILJOEN! <strong>%car%</strong> passeert <strong>500.000 %unit%</strong>.';

  @override
  String get board_system_milestone_600k =>
      '<strong>%car%</strong> gaat voorbij <strong>600.000 %unit%</strong>! Dat zijn vijftien rondjes om de evenaar van de aarde.';

  @override
  String get board_system_milestone_700k =>
      '<strong>%car%</strong> schiet voorbij <strong>700.000 %unit%</strong>! Je hebt bijna de afstand van de aarde naar Venus afgelegd.';

  @override
  String get board_system_milestone_800k =>
      '<strong>%car%</strong> raast voorbij <strong>800.000 %unit%</strong>! Nog maar 200.000 tot de magische miljoen.';

  @override
  String get board_system_milestone_900k =>
      '<strong>%car%</strong> dendert door <strong>900.000 %unit%</strong>! De voorlaatste mijlpaal.';

  @override
  String get board_system_milestone_1000k =>
      'EEN MILJOEN! <strong>%car%</strong> bereikt de ultieme mijlpaal: <strong>1.000.000 %unit%</strong>.';

  @override
  String get board_system_milestone_repeating =>
      '<strong>%car%</strong> is zojuist voorbij <strong>%milestone% %unit%</strong> gereden: wat een mooi getal.';
}
