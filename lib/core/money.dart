import 'package:intl/intl.dart';
import 'format.dart';

/// Currency metadata: ISO code, symbol and localized display name.
class CurrencyInfo {
  const CurrencyInfo(
    this.code,
    this.symbol,
    this.nameEn,
    this.nameAr, {
    this.decimals = 2,
  });

  final String code;
  final String symbol;
  final String nameEn;
  final String nameAr;
  final int decimals;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

/// Broad currency list so any business can invoice in its own currency.
const List<CurrencyInfo> kCurrencies = [
  CurrencyInfo('USD', r'$', 'US Dollar', 'دولار أمريكي'),
  CurrencyInfo('EUR', '€', 'Euro', 'يورو'),
  CurrencyInfo('GBP', '£', 'British Pound', 'جنيه إسترليني'),
  CurrencyInfo('SAR', 'ر.س', 'Saudi Riyal', 'ريال سعودي'),
  CurrencyInfo('AED', 'د.إ', 'UAE Dirham', 'درهم إماراتي'),
  CurrencyInfo('EGP', 'ج.م', 'Egyptian Pound', 'جنيه مصري'),
  CurrencyInfo('TRY', '₺', 'Turkish Lira', 'ليرة تركية'),
  CurrencyInfo('SYP', 'ل.س', 'Syrian Pound', 'ليرة سورية'),
  CurrencyInfo('JOD', 'د.أ', 'Jordanian Dinar', 'دينار أردني', decimals: 3),
  CurrencyInfo('KWD', 'د.ك', 'Kuwaiti Dinar', 'دينار كويتي', decimals: 3),
  CurrencyInfo('QAR', 'ر.ق', 'Qatari Riyal', 'ريال قطري'),
  CurrencyInfo('BHD', 'د.ب', 'Bahraini Dinar', 'دينار بحريني', decimals: 3),
  CurrencyInfo('OMR', 'ر.ع', 'Omani Rial', 'ريال عماني', decimals: 3),
  CurrencyInfo('IQD', 'ع.د', 'Iraqi Dinar', 'دينار عراقي', decimals: 0),
  CurrencyInfo('LBP', 'ل.ل', 'Lebanese Pound', 'ليرة لبنانية', decimals: 0),
  CurrencyInfo('MAD', 'د.م', 'Moroccan Dirham', 'درهم مغربي'),
  CurrencyInfo('DZD', 'د.ج', 'Algerian Dinar', 'دينار جزائري'),
  CurrencyInfo('TND', 'د.ت', 'Tunisian Dinar', 'دينار تونسي', decimals: 3),
  CurrencyInfo('LYD', 'د.ل', 'Libyan Dinar', 'دينار ليبي', decimals: 3),
  CurrencyInfo('SDG', 'ج.س', 'Sudanese Pound', 'جنيه سوداني'),
  CurrencyInfo('YER', 'ر.ي', 'Yemeni Rial', 'ريال يمني', decimals: 0),
  CurrencyInfo('CAD', r'C$', 'Canadian Dollar', 'دولار كندي'),
  CurrencyInfo('AUD', r'A$', 'Australian Dollar', 'دولار أسترالي'),
  CurrencyInfo('CHF', 'CHF', 'Swiss Franc', 'فرنك سويسري'),
  CurrencyInfo('CNY', '¥', 'Chinese Yuan', 'يوان صيني'),
  CurrencyInfo('JPY', '¥', 'Japanese Yen', 'ين ياباني', decimals: 0),
  CurrencyInfo('INR', '₹', 'Indian Rupee', 'روبية هندية'),
  CurrencyInfo('PKR', '₨', 'Pakistani Rupee', 'روبية باكستانية', decimals: 0),
  CurrencyInfo('RUB', '₽', 'Russian Ruble', 'روبل روسي'),
  CurrencyInfo('SEK', 'kr', 'Swedish Krona', 'كرونة سويدية'),
  CurrencyInfo('NOK', 'kr', 'Norwegian Krone', 'كرونة نرويجية'),
  CurrencyInfo('DKK', 'kr', 'Danish Krone', 'كرونة دنماركية'),
  CurrencyInfo('PLN', 'zł', 'Polish Zloty', 'زلوتي بولندي'),
  CurrencyInfo('BRL', r'R$', 'Brazilian Real', 'ريال برازيلي'),
  CurrencyInfo('MXN', r'M$', 'Mexican Peso', 'بيزو مكسيكي'),
  CurrencyInfo('ZAR', 'R', 'South African Rand', 'راند جنوب أفريقيا'),
  CurrencyInfo('NGN', '₦', 'Nigerian Naira', 'نايرا نيجيرية'),
  CurrencyInfo('KES', 'KSh', 'Kenyan Shilling', 'شلن كيني'),
  CurrencyInfo('USDT', 'USDT', 'Tether (crypto)', 'تيثر (عملة رقمية)'),
  CurrencyInfo('AFN', '؋', 'Afghan Afghani', 'أفغاني أفغانستان'),
  CurrencyInfo('ALL', 'L', 'Albanian Lek', 'لك ألباني'),
  CurrencyInfo('AMD', '֏', 'Armenian Dram', 'درام أرميني'),
  CurrencyInfo(
    'ANG',
    'ƒ',
    'Netherlands Antillean Guilder',
    'غيلدر الأنتيل الهولندية',
  ),
  CurrencyInfo('AOA', 'Kz', 'Angolan Kwanza', 'كوانزا أنغولي'),
  CurrencyInfo('ARS', r'AR$', 'Argentine Peso', 'بيزو أرجنتيني'),
  CurrencyInfo('AWG', 'ƒ', 'Aruban Florin', 'فلورن أروبي'),
  CurrencyInfo('AZN', '₼', 'Azerbaijani Manat', 'مانات أذربيجاني'),
  CurrencyInfo('BAM', 'KM', 'Bosnia-Herzegovina Mark', 'مارك البوسنة والهرسك'),
  CurrencyInfo('BBD', r'Bds$', 'Barbadian Dollar', 'دولار بربادوسي'),
  CurrencyInfo('BDT', '৳', 'Bangladeshi Taka', 'تاكا بنغلاديشي'),
  CurrencyInfo('BGN', 'лв', 'Bulgarian Lev', 'ليف بلغاري'),
  CurrencyInfo('BIF', 'FBu', 'Burundian Franc', 'فرنك بوروندي', decimals: 0),
  CurrencyInfo('BMD', r'BD$', 'Bermudian Dollar', 'دولار برمودي'),
  CurrencyInfo('BND', r'B$', 'Brunei Dollar', 'دولار بروناي'),
  CurrencyInfo('BOB', 'Bs', 'Bolivian Boliviano', 'بوليفيانو بوليفي'),
  CurrencyInfo('BSD', r'B$', 'Bahamian Dollar', 'دولار باهامي'),
  CurrencyInfo('BTN', 'Nu', 'Bhutanese Ngultrum', 'نغولترم بوتاني'),
  CurrencyInfo('BWP', 'P', 'Botswana Pula', 'بولا بوتسواني'),
  CurrencyInfo('BYN', 'Br', 'Belarusian Ruble', 'روبل بيلاروسي'),
  CurrencyInfo('BZD', r'BZ$', 'Belize Dollar', 'دولار بليزي'),
  CurrencyInfo('CDF', 'FC', 'Congolese Franc', 'فرنك كونغولي'),
  CurrencyInfo('CLP', r'CL$', 'Chilean Peso', 'بيزو تشيلي', decimals: 0),
  CurrencyInfo('COP', r'CO$', 'Colombian Peso', 'بيزو كولومبي', decimals: 0),
  CurrencyInfo('CRC', '₡', 'Costa Rican Colon', 'كولون كوستاريكي'),
  CurrencyInfo('CUP', '₱', 'Cuban Peso', 'بيزو كوبي'),
  CurrencyInfo('CVE', 'Esc', 'Cape Verdean Escudo', 'إسكودو كاب فيردي'),
  CurrencyInfo('CZK', 'Kč', 'Czech Koruna', 'كرونة تشيكية'),
  CurrencyInfo('DJF', 'Fdj', 'Djiboutian Franc', 'فرنك جيبوتي', decimals: 0),
  CurrencyInfo('DOP', r'RD$', 'Dominican Peso', 'بيزو دومينيكاني'),
  CurrencyInfo('ERN', 'Nfk', 'Eritrean Nakfa', 'ناكفا إريتري'),
  CurrencyInfo('ETB', 'Br', 'Ethiopian Birr', 'بير إثيوبي'),
  CurrencyInfo('FJD', r'FJ$', 'Fijian Dollar', 'دولار فيجي'),
  CurrencyInfo('FKP', '£', 'Falkland Islands Pound', 'جنيه جزر فوكلاند'),
  CurrencyInfo('GEL', '₾', 'Georgian Lari', 'لاري جورجي'),
  CurrencyInfo('GHS', '₵', 'Ghanaian Cedi', 'سيدي غاني'),
  CurrencyInfo('GIP', '£', 'Gibraltar Pound', 'جنيه جبل طارق'),
  CurrencyInfo('GMD', 'D', 'Gambian Dalasi', 'دلاسي غامبي'),
  CurrencyInfo('GNF', 'FG', 'Guinean Franc', 'فرنك غيني', decimals: 0),
  CurrencyInfo('GTQ', 'Q', 'Guatemalan Quetzal', 'كتزال غواتيمالي'),
  CurrencyInfo('GYD', r'G$', 'Guyanese Dollar', 'دولار غياني'),
  CurrencyInfo('HKD', r'HK$', 'Hong Kong Dollar', 'دولار هونغ كونغ'),
  CurrencyInfo('HNL', 'L', 'Honduran Lempira', 'لمبيرا هندوراسي'),
  CurrencyInfo('HTG', 'G', 'Haitian Gourde', 'غورد هايتي'),
  CurrencyInfo('HUF', 'Ft', 'Hungarian Forint', 'فورنت مجري', decimals: 0),
  CurrencyInfo(
    'IDR',
    'Rp',
    'Indonesian Rupiah',
    'روبية إندونيسية',
    decimals: 0,
  ),
  CurrencyInfo('ILS', '₪', 'Israeli Shekel', 'شيكل إسرائيلي'),
  CurrencyInfo('ISK', 'kr', 'Icelandic Krona', 'كرونة آيسلندية', decimals: 0),
  CurrencyInfo('JMD', r'J$', 'Jamaican Dollar', 'دولار جامايكي'),
  CurrencyInfo('KZT', '₸', 'Kazakhstani Tenge', 'تنغي كازاخستاني'),
  CurrencyInfo('KGS', 'с', 'Kyrgyzstani Som', 'سوم قيرغيزستاني'),
  CurrencyInfo('KHR', '៛', 'Cambodian Riel', 'ريل كمبودي'),
  CurrencyInfo('KMF', 'CF', 'Comorian Franc', 'فرنك قمري', decimals: 0),
  CurrencyInfo('KRW', '₩', 'South Korean Won', 'وون كوري جنوبي', decimals: 0),
  CurrencyInfo('KYD', r'CI$', 'Cayman Islands Dollar', 'دولار جزر كايمان'),
  CurrencyInfo('LAK', '₭', 'Lao Kip', 'كيب لاوسي', decimals: 0),
  CurrencyInfo('LKR', 'Rs', 'Sri Lankan Rupee', 'روبية سريلانكية'),
  CurrencyInfo('LRD', r'L$', 'Liberian Dollar', 'دولار ليبيري'),
  CurrencyInfo('LSL', 'L', 'Lesotho Loti', 'لوتي ليسوتو'),
  CurrencyInfo('MDL', 'L', 'Moldovan Leu', 'ليو مولدوفي'),
  CurrencyInfo('MGA', 'Ar', 'Malagasy Ariary', 'أرياري مدغشقري', decimals: 0),
  CurrencyInfo('MKD', 'ден', 'Macedonian Denar', 'دينار مقدوني'),
  CurrencyInfo('MMK', 'K', 'Myanmar Kyat', 'كيات ميانماري', decimals: 0),
  CurrencyInfo('MNT', '₮', 'Mongolian Tugrik', 'توغروغ منغولي', decimals: 0),
  CurrencyInfo('MOP', 'P', 'Macanese Pataca', 'باتاكا ماكاوية'),
  CurrencyInfo('MRU', 'UM', 'Mauritanian Ouguiya', 'أوقية موريتانية'),
  CurrencyInfo('MUR', '₨', 'Mauritian Rupee', 'روبية موريشية'),
  CurrencyInfo('MVR', 'Rf', 'Maldivian Rufiyaa', 'روفية مالديفية'),
  CurrencyInfo('MWK', 'MK', 'Malawian Kwacha', 'كواشا مالاوي'),
  CurrencyInfo('MYR', 'RM', 'Malaysian Ringgit', 'رينغيت ماليزي'),
  CurrencyInfo('MZN', 'MT', 'Mozambican Metical', 'متكال موزمبيقي'),
  CurrencyInfo('NAD', r'N$', 'Namibian Dollar', 'دولار ناميبي'),
  CurrencyInfo('NIO', r'C$', 'Nicaraguan Cordoba', 'كوردوبا نيكاراغوية'),
  CurrencyInfo('NPR', '₨', 'Nepalese Rupee', 'روبية نيبالية'),
  CurrencyInfo('NZD', r'NZ$', 'New Zealand Dollar', 'دولار نيوزيلندي'),
  CurrencyInfo('PAB', 'B/.', 'Panamanian Balboa', 'بالبوا بنمي'),
  CurrencyInfo('PEN', 'S/', 'Peruvian Sol', 'سول بيروفي'),
  CurrencyInfo(
    'PGK',
    'K',
    'Papua New Guinean Kina',
    'كينا بابوا غينيا الجديدة',
  ),
  CurrencyInfo('PHP', '₱', 'Philippine Peso', 'بيزو فلبيني'),
  CurrencyInfo(
    'PYG',
    '₲',
    'Paraguayan Guarani',
    'غواراني باراغواي',
    decimals: 0,
  ),
  CurrencyInfo('RON', 'lei', 'Romanian Leu', 'ليو روماني'),
  CurrencyInfo('RSD', 'дин', 'Serbian Dinar', 'دينار صربي'),
  CurrencyInfo('RWF', 'FRw', 'Rwandan Franc', 'فرنك رواندي', decimals: 0),
  CurrencyInfo('SBD', r'SI$', 'Solomon Islands Dollar', 'دولار جزر سليمان'),
  CurrencyInfo('SCR', '₨', 'Seychellois Rupee', 'روبية سيشلية'),
  CurrencyInfo('SGD', r'S$', 'Singapore Dollar', 'دولار سنغافوري'),
  CurrencyInfo('SOS', 'Sh', 'Somali Shilling', 'شلن صومالي', decimals: 0),
  CurrencyInfo('SRD', r'Sr$', 'Surinamese Dollar', 'دولار سورينامي'),
  CurrencyInfo('SSP', '£', 'South Sudanese Pound', 'جنيه جنوب السودان'),
  CurrencyInfo('STN', 'Db', 'Sao Tome Dobra', 'دوبرا ساو تومي'),
  CurrencyInfo('SVC', '₡', 'Salvadoran Colon', 'كولون سلفادوري'),
  CurrencyInfo('SZL', 'E', 'Eswatini Lilangeni', 'ليلانغيني إسواتيني'),
  CurrencyInfo('THB', '฿', 'Thai Baht', 'بات تايلندي'),
  CurrencyInfo('TJS', 'SM', 'Tajikistani Somoni', 'سوموني طاجيكي'),
  CurrencyInfo('TMT', 'm', 'Turkmenistani Manat', 'مانات تركماني'),
  CurrencyInfo('TOP', r'T$', 'Tongan Paanga', 'بانغا تونغي'),
  CurrencyInfo(
    'TTD',
    r'TT$',
    'Trinidad and Tobago Dollar',
    'دولار ترينيداد وتوباغو',
  ),
  CurrencyInfo('TWD', r'NT$', 'New Taiwan Dollar', 'دولار تايواني'),
  CurrencyInfo('TZS', 'TSh', 'Tanzanian Shilling', 'شلن تنزاني', decimals: 0),
  CurrencyInfo('UAH', '₴', 'Ukrainian Hryvnia', 'هريفنيا أوكرانية'),
  CurrencyInfo('UGX', 'USh', 'Ugandan Shilling', 'شلن أوغندي', decimals: 0),
  CurrencyInfo('UYU', r'$', 'Uruguayan Peso', 'بيزو أوروغواي'),
  CurrencyInfo('UZS', 'soʻm', 'Uzbekistani Som', 'سوم أوزبكي', decimals: 0),
  CurrencyInfo('VES', 'Bs.S', 'Venezuelan Bolivar', 'بوليفار فنزويلي'),
  CurrencyInfo('VND', '₫', 'Vietnamese Dong', 'دونغ فيتنامي', decimals: 0),
  CurrencyInfo('VUV', 'VT', 'Vanuatu Vatu', 'فاتو فانواتي', decimals: 0),
  CurrencyInfo('WST', 'T', 'Samoan Tala', 'تالا ساموانية'),
  CurrencyInfo(
    'XAF',
    'FCFA',
    'Central African CFA Franc',
    'فرنك وسط أفريقي',
    decimals: 0,
  ),
  CurrencyInfo('XCD', r'EC$', 'East Caribbean Dollar', 'دولار شرق الكاريبي'),
  CurrencyInfo(
    'XOF',
    'CFA',
    'West African CFA Franc',
    'فرنك غرب أفريقي',
    decimals: 0,
  ),
  CurrencyInfo('XPF', '₣', 'CFP Franc', 'فرنك المحيط الهادئ', decimals: 0),
  CurrencyInfo('ZMW', 'ZK', 'Zambian Kwacha', 'كواشا زامبي'),
  CurrencyInfo('ZWG', 'ZiG', 'Zimbabwe Gold', 'ذهب زيمبابوي'),
];

CurrencyInfo currencyInfo(String code) => kCurrencies.firstWhere(
  (c) => c.code == code,
  orElse: () => CurrencyInfo(code, code, code, code),
);

/// Latin digits (0-9) in every language (owner rule): numbers always use
/// the 'en' formatter; only the currency symbol/name is localized.
String formatMoney(double amount, String currencyCode, String languageCode) {
  final info = currencyInfo(currencyCode);
  // Latin digits in every language (owner rule). Arabic therefore formats as
  // English; the other locales keep their own grouping and decimal marks,
  // which are Latin digits already.
  final locale = languageCode == 'ar' ? 'en' : languageCode;
  final formatted = info.decimals == 2
      ? formatNumberIn(amount, locale, pattern: '#,##0.00')
      : formatNumberIn(amount, locale, pattern: '#,##0.${'0' * info.decimals}');
  if (languageCode == 'ar') return '$formatted\u00A0${info.symbol}';
  final ascii = info.symbol.codeUnits.every((u) => u < 128);
  return ascii ? '${info.symbol}$formatted' : '${info.code} $formatted';
}

/// Money as an editable field shows it: no thousands grouping (a grouped
/// value would jump while typing) but the locale's own decimal separator, so
/// a Turkish field reads 4500,00 and an English one 4500.00. Latin digits.
String formatMoneyField(double amount, String languageCode) {
  final locale = languageCode == 'ar' ? 'en' : languageCode;
  return formatNumberIn(amount, locale, pattern: '0.00');
}

/// Plain money text: the same symbol placement as [formatMoney] but no
/// thousands grouping and a dot decimal, in Latin digits.
///
/// Used where the amount is edited in a field and for the total of the same
/// row, so one row never shows two formats for one number.
String formatMoneyPlain(
  double amount,
  String currencyCode,
  String languageCode,
) {
  final info = currencyInfo(currencyCode);
  final text = amount.toStringAsFixed(info.decimals);
  if (languageCode == 'ar') return '$text\u00A0${info.symbol}';
  final ascii = info.symbol.codeUnits.every((u) => u < 128);
  return ascii ? '${info.symbol}$text' : '${info.code} $text';
}

/// Compact money format without decimals when the value is whole.
String formatMoneyCompact(
  double amount,
  String currencyCode,
  String languageCode,
) {
  final info = currencyInfo(currencyCode);
  final locale = languageCode == 'ar' ? 'en' : languageCode;
  final hasFraction = amount != amount.roundToDouble();
  final pattern = info.decimals == 0 || !hasFraction ? '#,##0' : '#,##0.00';
  final formatted = formatNumberIn(amount, locale, pattern: pattern);
  if (languageCode == 'ar') return '$formatted\u00A0${info.symbol}';
  final ascii = info.symbol.codeUnits.every((u) => u < 128);
  return ascii ? '${info.symbol}$formatted' : '${info.code} $formatted';
}

/// Formats an ISO date key (yyyy-MM-dd) as a readable local date.
String formatDate(String key, String languageCode) {
  if (key.isEmpty) return '';
  try {
    final p = key.split('-').map(int.parse).toList();
    final d = DateTime(p[0], p[1], p[2]);
    const locales = {'en', 'ar', 'tr', 'es', 'de', 'fr', 'pt'};
    // Localized month names, Latin digits always (owner rule). Portuguese
    // month names are long enough to wrap a date chip onto two lines, so it
    // uses the numeric form Brazilians read every day.
    final formatted = languageCode == 'pt'
        ? formatFixed(d, 'dd/MM/yyyy')
        : formatSkeleton(
            d,
            locales.contains(languageCode) ? languageCode : 'en',
            'yMMMd',
          );
    return formatted.replaceAllMapped(
      RegExp(r'[\u0660-\u0669\u06F0-\u06F9]'),
      (m) {
        final c = m[0]!.codeUnitAt(0);
        return '${c >= 0x6F0 ? c - 0x6F0 : c - 0x660}';
      },
    );
  } catch (_) {
    return key;
  }
}
