import '../domain/whatsapp_models.dart';

/// Official Meta WhatsApp Business Platform API integration contract.
///
/// Future implementations should use Meta Embedded Signup / OAuth via the
/// backend server (never WhatsApp Web automation or QR-code scraping).
abstract interface class WhatsappApiService {
  Future<WhatsappAccountInfo> getAccountStatus();

  /// Initiates Meta Embedded Signup / OAuth flow via backend.
  Future<WhatsappAccountInfo> connectWithMetaEmbeddedSignup();

  Future<WhatsappAccountInfo> refreshToken();

  Future<WhatsappAccountInfo> disconnect();

  Future<List<WhatsappTemplate>> syncTemplates(
    List<WhatsappTemplate> current,
  );
}

/// Safe demo stub until backend Meta Cloud API endpoints are connected.
class StubWhatsappApiService implements WhatsappApiService {
  WhatsappAccountInfo _account = const WhatsappAccountInfo(
    businessName: 'Sharma Electronics',
    maskedPhoneNumber: '+91 98765 •••10',
    phoneNumberId: 'PNID-••••-8492',
    wabaId: 'WABA-••••-3107',
    status: WhatsappConnectionStatus.notConnected,
  );

  @override
  Future<WhatsappAccountInfo> getAccountStatus() async => _account;

  @override
  Future<WhatsappAccountInfo> connectWithMetaEmbeddedSignup() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _account = _account.copyWith(
      status: WhatsappConnectionStatus.connectedDemo,
    );
    return _account;
  }

  @override
  Future<WhatsappAccountInfo> refreshToken() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _account;
  }

  @override
  Future<WhatsappAccountInfo> disconnect() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _account = _account.copyWith(
      status: WhatsappConnectionStatus.notConnected,
    );
    return _account;
  }

  @override
  Future<List<WhatsappTemplate>> syncTemplates(
    List<WhatsappTemplate> current,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return current;
  }
}
