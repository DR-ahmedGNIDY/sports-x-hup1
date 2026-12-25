import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'Sport X Hub'**
  String get appTitle;

  /// No description provided for @themeToggleTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الوضع الليلي'**
  String get themeToggleTooltip;

  /// No description provided for @switchToEnglish.
  ///
  /// In ar, this message translates to:
  /// **'التبديل إلى الإنجليزية'**
  String get switchToEnglish;

  /// No description provided for @switchToArabic.
  ///
  /// In ar, this message translates to:
  /// **'التبديل إلى العربية'**
  String get switchToArabic;

  /// No description provided for @rolePlayer.
  ///
  /// In ar, this message translates to:
  /// **'لاعب'**
  String get rolePlayer;

  /// No description provided for @roleClub.
  ///
  /// In ar, this message translates to:
  /// **'نادي'**
  String get roleClub;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور جديدة'**
  String get newPasswordLabel;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور الجديدة'**
  String get confirmNewPasswordLabel;

  /// No description provided for @authWelcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بعودتك'**
  String get authWelcomeBack;

  /// No description provided for @authLogIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get authLogIn;

  /// No description provided for @authEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmailLabel;

  /// No description provided for @authEmailValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صحيحًا'**
  String get authEmailValidation;

  /// No description provided for @authIdentifierLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو رقم الموبايل'**
  String get authIdentifierLabel;

  /// No description provided for @authIdentifierValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني أو رقم موبايلك'**
  String get authIdentifierValidation;

  /// No description provided for @authPasswordValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get authPasswordValidation;

  /// No description provided for @authForgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get authForgotPassword;

  /// No description provided for @authNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get authNoAccount;

  /// No description provided for @authRegister.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authRegister;

  /// No description provided for @authNoAccountRegisterMobile.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ إنشاء حساب'**
  String get authNoAccountRegisterMobile;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authCreateAccountTitle;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل'**
  String get authPasswordMinLength;

  /// No description provided for @authConfirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين'**
  String get authPasswordMismatch;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get authForgotPasswordTitle;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعيين كلمة مرور جديدة'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordAppBarTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get authResetPasswordAppBarTitle;

  /// No description provided for @authForgotSentMessage.
  ///
  /// In ar, this message translates to:
  /// **'إذا كان هناك حساب مسجل بهذا البريد الإلكتروني، تم إرسال رابط إعادة التعيين. في بيئة التطوير، تحقق من سجل الـ backend للحصول على الرابط.'**
  String get authForgotSentMessage;

  /// No description provided for @authSendResetLink.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رابط إعادة التعيين'**
  String get authSendResetLink;

  /// No description provided for @authBackToLogin.
  ///
  /// In ar, this message translates to:
  /// **'العودة لتسجيل الدخول'**
  String get authBackToLogin;

  /// No description provided for @authResetDoneMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم إعادة تعيين كلمة المرور بنجاح. يمكنك تسجيل الدخول الآن.'**
  String get authResetDoneMessage;

  /// No description provided for @authGoToLogin.
  ///
  /// In ar, this message translates to:
  /// **'الذهاب لتسجيل الدخول'**
  String get authGoToLogin;

  /// No description provided for @authResetPasswordButton.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get authResetPasswordButton;

  /// No description provided for @authResetTokenMissing.
  ///
  /// In ar, this message translates to:
  /// **'رابط إعادة التعيين هذا غير مكتمل.'**
  String get authResetTokenMissing;

  /// No description provided for @marketingNavHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get marketingNavHome;

  /// No description provided for @marketingNavPlayers.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون'**
  String get marketingNavPlayers;

  /// No description provided for @marketingNavClubs.
  ///
  /// In ar, this message translates to:
  /// **'الأندية'**
  String get marketingNavClubs;

  /// No description provided for @marketingNavAbout.
  ///
  /// In ar, this message translates to:
  /// **'من نحن'**
  String get marketingNavAbout;

  /// No description provided for @marketingNavPricing.
  ///
  /// In ar, this message translates to:
  /// **'الأسعار'**
  String get marketingNavPricing;

  /// No description provided for @marketingNavContact.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get marketingNavContact;

  /// No description provided for @homeHeroTitle.
  ///
  /// In ar, this message translates to:
  /// **'هنا يتم اكتشاف اللاعبين.'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اللاعب يبني ملفًا شخصيًا موثوقًا. النادي يجد هذا اللاعب من خلال البحث. النادي يتواصل معه مباشرة — بدون وسيط، بدون تعقيد.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeGetStarted.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get homeGetStarted;

  /// No description provided for @homeBrowsePlayers.
  ///
  /// In ar, this message translates to:
  /// **'تصفح اللاعبين'**
  String get homeBrowsePlayers;

  /// No description provided for @homeFeatureBuildTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابنِ ملفك الشخصي'**
  String get homeFeatureBuildTitle;

  /// No description provided for @homeFeatureBuildBody.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الشخصية، الإحصائيات الرياضية، الصور، الفيديو، الإنجازات، وبيانات التواصل — كل ما يحتاجه النادي لتقييمك.'**
  String get homeFeatureBuildBody;

  /// No description provided for @homeFeatureFoundTitle.
  ///
  /// In ar, this message translates to:
  /// **'كن مكتشفًا'**
  String get homeFeatureFoundTitle;

  /// No description provided for @homeFeatureFoundBody.
  ///
  /// In ar, this message translates to:
  /// **'الأندية تبحث حسب الدولة، العمر، المركز، الطول، الوزن، القدم المفضلة، والرياضة — لتصل بالضبط لمن تحتاجه.'**
  String get homeFeatureFoundBody;

  /// No description provided for @homeFeatureContactedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مباشر'**
  String get homeFeatureContactedTitle;

  /// No description provided for @homeFeatureContactedBody.
  ///
  /// In ar, this message translates to:
  /// **'واتساب، بريد إلكتروني، أو هاتف — النادي يتواصل معك مباشرة في اللحظة التي يجدك فيها.'**
  String get homeFeatureContactedBody;

  /// No description provided for @installAppLabel.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت التطبيق'**
  String get installAppLabel;

  /// No description provided for @installAppIosTitle.
  ///
  /// In ar, this message translates to:
  /// **'التثبيت على الشاشة الرئيسية'**
  String get installAppIosTitle;

  /// No description provided for @installAppIosStep1.
  ///
  /// In ar, this message translates to:
  /// **'اضغط زر المشاركة في شريط Safari.'**
  String get installAppIosStep1;

  /// No description provided for @installAppIosStep2.
  ///
  /// In ar, this message translates to:
  /// **'اختر «إضافة إلى الشاشة الرئيسية».'**
  String get installAppIosStep2;

  /// No description provided for @installAppIosStep3.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «إضافة» — سيفتح التطبيق بملء الشاشة بعدها.'**
  String get installAppIosStep3;

  /// No description provided for @aboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن Sport X Hub'**
  String get aboutTitle;

  /// No description provided for @aboutBody1.
  ///
  /// In ar, this message translates to:
  /// **'Sport X Hub سوق احترافي لاكتشاف المواهب الرياضية يربط بين اللاعبين والأندية. منصتنا موجودة لتحقيق حلقة واحدة: اللاعب يبني ملفًا شخصيًا موثوقًا، والنادي يجد هذا اللاعب من خلال البحث، والنادي يتواصل معه مباشرة.'**
  String get aboutBody1;

  /// No description provided for @aboutBody2.
  ///
  /// In ar, this message translates to:
  /// **'بدون تعقيد، بدون وسيط، بدون مميزات زائدة — فقط أسرع طريق من ملف شخصي حقيقي إلى محادثة حقيقية.'**
  String get aboutBody2;

  /// No description provided for @pricingTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأسعار'**
  String get pricingTitle;

  /// No description provided for @pricingSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام إلى Sport X Hub مجاني خلال فترة الإطلاق.'**
  String get pricingSubtitle;

  /// No description provided for @pricingFree.
  ///
  /// In ar, this message translates to:
  /// **'مجاني'**
  String get pricingFree;

  /// No description provided for @pricingPlayerFeature1.
  ///
  /// In ar, this message translates to:
  /// **'ملف لاعب كامل مع صور وفيديو'**
  String get pricingPlayerFeature1;

  /// No description provided for @pricingPlayerFeature2.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات وروابط التواصل الاجتماعي'**
  String get pricingPlayerFeature2;

  /// No description provided for @pricingPlayerFeature3.
  ///
  /// In ar, this message translates to:
  /// **'إظهار عام أو خاص'**
  String get pricingPlayerFeature3;

  /// No description provided for @pricingPlayerFeature4.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مباشر من الأندية المهتمة'**
  String get pricingPlayerFeature4;

  /// No description provided for @pricingClubFeature1.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن اللاعبين بـ 7 فلاتر'**
  String get pricingClubFeature1;

  /// No description provided for @pricingClubFeature2.
  ///
  /// In ar, this message translates to:
  /// **'حفظ اللاعبين في قائمة مختصرة'**
  String get pricingClubFeature2;

  /// No description provided for @pricingClubFeature3.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مباشر عبر واتساب / بريد إلكتروني / هاتف'**
  String get pricingClubFeature3;

  /// No description provided for @pricingClubFeature4.
  ///
  /// In ar, this message translates to:
  /// **'صفحة ملف تعريفي للنادي'**
  String get pricingClubFeature4;

  /// No description provided for @contactTitle.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get contactTitle;

  /// No description provided for @contactSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أسئلة، ملاحظات، أو استفسارات شراكة — أرسل لنا رسالة.'**
  String get contactSubtitle;

  /// No description provided for @contactNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get contactNameLabel;

  /// No description provided for @contactMessageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرسالة'**
  String get contactMessageLabel;

  /// No description provided for @contactRequiredValidation.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get contactRequiredValidation;

  /// No description provided for @contactSendMessage.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرسالة'**
  String get contactSendMessage;

  /// No description provided for @contactSuccessMessage.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا لك — استلمنا رسالتك وسنتواصل معك قريبًا.'**
  String get contactSuccessMessage;

  /// No description provided for @playersNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد لاعبون مطابقون لهذه الفلاتر.'**
  String get playersNoResults;

  /// No description provided for @filtersTooltip.
  ///
  /// In ar, this message translates to:
  /// **'الفلاتر'**
  String get filtersTooltip;

  /// No description provided for @playerSearchNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم اللاعب'**
  String get playerSearchNameLabel;

  /// No description provided for @searchResultsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} لاعب متاح'**
  String searchResultsCountLabel(int count);

  /// No description provided for @clubsListingTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأندية على Sport X Hub'**
  String get clubsListingTitle;

  /// No description provided for @clubsNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أندية لعرضها حاليًا.'**
  String get clubsNoResults;

  /// No description provided for @clubSearchNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم النادي'**
  String get clubSearchNameLabel;

  /// No description provided for @unnamedClub.
  ///
  /// In ar, this message translates to:
  /// **'نادٍ بدون اسم'**
  String get unnamedClub;

  /// No description provided for @dashboardRoleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'أدمن'**
  String get dashboardRoleAdmin;

  /// No description provided for @dashboardTitleWithRole.
  ///
  /// In ar, this message translates to:
  /// **'لوحة تحكم {role}'**
  String dashboardTitleWithRole(String role);

  /// No description provided for @dashboardComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'لوحة تحكم {role} — قريبًا في مرحلة لاحقة'**
  String dashboardComingSoon(String role);

  /// No description provided for @dashboardSidebarTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get dashboardSidebarTitle;

  /// No description provided for @dashboardLatestNewsTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر الأخبار'**
  String get dashboardLatestNewsTitle;

  /// No description provided for @dashboardStatsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إحصائيات النادي'**
  String get dashboardStatsTitle;

  /// No description provided for @dashboardMyProfile.
  ///
  /// In ar, this message translates to:
  /// **'ملفي الشخصي'**
  String get dashboardMyProfile;

  /// No description provided for @dashboardEditProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get dashboardEditProfile;

  /// No description provided for @dashboardAdminUsers.
  ///
  /// In ar, this message translates to:
  /// **'الأدمن — المستخدمون'**
  String get dashboardAdminUsers;

  /// No description provided for @dashboardAdminPlayersClubs.
  ///
  /// In ar, this message translates to:
  /// **'الأدمن — اللاعبون والأندية'**
  String get dashboardAdminPlayersClubs;

  /// No description provided for @dashboardMyClub.
  ///
  /// In ar, this message translates to:
  /// **'ملف النادي'**
  String get dashboardMyClub;

  /// No description provided for @dashboardEditClubProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل ملف النادي'**
  String get dashboardEditClubProfile;

  /// No description provided for @dashboardSearchPlayers.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن اللاعبين'**
  String get dashboardSearchPlayers;

  /// No description provided for @mobileSearchNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'البحث'**
  String get mobileSearchNavLabel;

  /// No description provided for @dashboardSavedPlayers.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون المحفوظون'**
  String get dashboardSavedPlayers;

  /// No description provided for @dashboardAccountSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الحساب'**
  String get dashboardAccountSettings;

  /// No description provided for @dashboardAdminMobileHint.
  ///
  /// In ar, this message translates to:
  /// **'أدوات الأدمن متاحة على الحاسوب فقط.'**
  String get dashboardAdminMobileHint;

  /// No description provided for @dashboardNavSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get dashboardNavSettings;

  /// No description provided for @logoutTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logoutTooltip;

  /// No description provided for @saveLabel.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get saveLabel;

  /// No description provided for @cancelLabel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelLabel;

  /// No description provided for @deleteLabel.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteLabel;

  /// No description provided for @previousPageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة السابقة'**
  String get previousPageLabel;

  /// No description provided for @nextPageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get nextPageLabel;

  /// No description provided for @showPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPasswordLabel;

  /// No description provided for @hidePasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePasswordLabel;

  /// No description provided for @clearSearchLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسح البحث'**
  String get clearSearchLabel;

  /// No description provided for @editLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get editLabel;

  /// No description provided for @sendLabel.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get sendLabel;

  /// No description provided for @playLabel.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get playLabel;

  /// No description provided for @pauseLabel.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get pauseLabel;

  /// No description provided for @removeLabel.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get removeLabel;

  /// No description provided for @anyOption.
  ///
  /// In ar, this message translates to:
  /// **'أي'**
  String get anyOption;

  /// No description provided for @previewLabel.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get previewLabel;

  /// No description provided for @sectionAboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'نبذة'**
  String get sectionAboutTitle;

  /// No description provided for @backLabel.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get backLabel;

  /// No description provided for @backToPlayersLabel.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى اللاعبين'**
  String get backToPlayersLabel;

  /// No description provided for @shareProfileLabel.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الملف'**
  String get shareProfileLabel;

  /// No description provided for @shareProfileLinkCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رابط الملف الشخصي'**
  String get shareProfileLinkCopied;

  /// No description provided for @ageLabel.
  ///
  /// In ar, this message translates to:
  /// **'العمر'**
  String get ageLabel;

  /// No description provided for @birthYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة الميلاد'**
  String get birthYearLabel;

  /// No description provided for @playerProfileBadge.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي للاعب'**
  String get playerProfileBadge;

  /// No description provided for @playerInformationTitle.
  ///
  /// In ar, this message translates to:
  /// **'معلومات اللاعب'**
  String get playerInformationTitle;

  /// No description provided for @noClubTitle.
  ///
  /// In ar, this message translates to:
  /// **'بدون نادٍ'**
  String get noClubTitle;

  /// No description provided for @noClubSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'غير منضم لأي نادٍ حاليًا'**
  String get noClubSubtitle;

  /// No description provided for @personalInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الشخصية'**
  String get personalInfoTitle;

  /// No description provided for @firstNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الأول'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم العائلة'**
  String get lastNameLabel;

  /// No description provided for @dateOfBirthLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get dateOfBirthLabel;

  /// No description provided for @selectDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخًا'**
  String get selectDateLabel;

  /// No description provided for @nationalityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجنسية'**
  String get nationalityLabel;

  /// No description provided for @countryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get countryLabel;

  /// No description provided for @cityLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get cityLabel;

  /// No description provided for @sportsInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الرياضية'**
  String get sportsInfoTitle;

  /// No description provided for @sportLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرياضة'**
  String get sportLabel;

  /// No description provided for @positionLabel.
  ///
  /// In ar, this message translates to:
  /// **'المركز'**
  String get positionLabel;

  /// No description provided for @footballPositionSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز اللعب'**
  String get footballPositionSectionTitle;

  /// No description provided for @footballPositionPickerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر مركزك الأساسي في الملعب'**
  String get footballPositionPickerSubtitle;

  /// No description provided for @footballPositionEditHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على مركز لتعيينه كمركز أساسي (اضغط مرة أخرى لإلغائه). اضغط مطولًا لإضافته أو إزالته كمركز بديل.'**
  String get footballPositionEditHint;

  /// No description provided for @footballPositionViewHint.
  ///
  /// In ar, this message translates to:
  /// **'المراكز المميزة تعرض مراكز هذا اللاعب.'**
  String get footballPositionViewHint;

  /// No description provided for @footballPositionPrimaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'مركزك الحالي'**
  String get footballPositionPrimaryLabel;

  /// No description provided for @footballPositionSecondaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'مركز بديل'**
  String get footballPositionSecondaryLabel;

  /// No description provided for @footballPositionOtherLabel.
  ///
  /// In ar, this message translates to:
  /// **'المراكز الأخرى'**
  String get footballPositionOtherLabel;

  /// No description provided for @footballPositionNoneSelected.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تحديد مركز بعد'**
  String get footballPositionNoneSelected;

  /// No description provided for @footballPositionGk.
  ///
  /// In ar, this message translates to:
  /// **'حارس مرمى'**
  String get footballPositionGk;

  /// No description provided for @footballPositionLb.
  ///
  /// In ar, this message translates to:
  /// **'ظهير أيسر'**
  String get footballPositionLb;

  /// No description provided for @footballPositionCb.
  ///
  /// In ar, this message translates to:
  /// **'قلب دفاع'**
  String get footballPositionCb;

  /// No description provided for @footballPositionRb.
  ///
  /// In ar, this message translates to:
  /// **'ظهير أيمن'**
  String get footballPositionRb;

  /// No description provided for @footballPositionCdm.
  ///
  /// In ar, this message translates to:
  /// **'وسط دفاعي'**
  String get footballPositionCdm;

  /// No description provided for @footballPositionCm.
  ///
  /// In ar, this message translates to:
  /// **'وسط الملعب'**
  String get footballPositionCm;

  /// No description provided for @footballPositionCam.
  ///
  /// In ar, this message translates to:
  /// **'صانع ألعاب'**
  String get footballPositionCam;

  /// No description provided for @footballPositionLw.
  ///
  /// In ar, this message translates to:
  /// **'جناح أيسر'**
  String get footballPositionLw;

  /// No description provided for @footballPositionRw.
  ///
  /// In ar, this message translates to:
  /// **'جناح أيمن'**
  String get footballPositionRw;

  /// No description provided for @footballPositionSt.
  ///
  /// In ar, this message translates to:
  /// **'مهاجم'**
  String get footballPositionSt;

  /// No description provided for @footballPositionCf.
  ///
  /// In ar, this message translates to:
  /// **'مهاجم صريح'**
  String get footballPositionCf;

  /// No description provided for @footballPositionGkDesc.
  ///
  /// In ar, this message translates to:
  /// **'حماية المرمى والتصدي للكرات'**
  String get footballPositionGkDesc;

  /// No description provided for @footballPositionLbDesc.
  ///
  /// In ar, this message translates to:
  /// **'دعم الدفاع والهجوم من الجهة اليسرى'**
  String get footballPositionLbDesc;

  /// No description provided for @footballPositionCbDesc.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الهجمات وحماية المرمى'**
  String get footballPositionCbDesc;

  /// No description provided for @footballPositionRbDesc.
  ///
  /// In ar, this message translates to:
  /// **'دعم الدفاع والهجوم من الجهة اليمنى'**
  String get footballPositionRbDesc;

  /// No description provided for @footballPositionCdmDesc.
  ///
  /// In ar, this message translates to:
  /// **'حماية الدفاع واستعادة الكرات'**
  String get footballPositionCdmDesc;

  /// No description provided for @footballPositionCmDesc.
  ///
  /// In ar, this message translates to:
  /// **'ربط الدفاع بالهجوم'**
  String get footballPositionCmDesc;

  /// No description provided for @footballPositionCamDesc.
  ///
  /// In ar, this message translates to:
  /// **'صناعة الفرص وكسر خطوط الدفاع'**
  String get footballPositionCamDesc;

  /// No description provided for @footballPositionLwDesc.
  ///
  /// In ar, this message translates to:
  /// **'سرعة ومهارة على الطرف الأيسر'**
  String get footballPositionLwDesc;

  /// No description provided for @footballPositionRwDesc.
  ///
  /// In ar, this message translates to:
  /// **'سرعة ومهارة على الطرف الأيمن'**
  String get footballPositionRwDesc;

  /// No description provided for @footballPositionStDesc.
  ///
  /// In ar, this message translates to:
  /// **'هداف الفريق ورأس الحربة'**
  String get footballPositionStDesc;

  /// No description provided for @footballPositionCfDesc.
  ///
  /// In ar, this message translates to:
  /// **'مهاجم أمامي وصانع الفرص'**
  String get footballPositionCfDesc;

  /// No description provided for @basketballPositionSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز اللعب'**
  String get basketballPositionSectionTitle;

  /// No description provided for @basketballPositionPickerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر مركزك الأساسي في الملعب'**
  String get basketballPositionPickerSubtitle;

  /// No description provided for @basketballPositionEditHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على مركز لتعيينه كمركز أساسي (اضغط مرة أخرى لإلغائه). اضغط مطولًا لإضافته أو إزالته كمركز بديل.'**
  String get basketballPositionEditHint;

  /// No description provided for @basketballPositionViewHint.
  ///
  /// In ar, this message translates to:
  /// **'المراكز المميزة تعرض مراكز هذا اللاعب.'**
  String get basketballPositionViewHint;

  /// No description provided for @basketballPositionPrimaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'مركزك الحالي'**
  String get basketballPositionPrimaryLabel;

  /// No description provided for @basketballPositionSecondaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'مركز بديل'**
  String get basketballPositionSecondaryLabel;

  /// No description provided for @basketballPositionOtherLabel.
  ///
  /// In ar, this message translates to:
  /// **'المراكز الأخرى'**
  String get basketballPositionOtherLabel;

  /// No description provided for @basketballPositionNoneSelected.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تحديد مركز بعد'**
  String get basketballPositionNoneSelected;

  /// No description provided for @basketballPositionPg.
  ///
  /// In ar, this message translates to:
  /// **'صانع اللعب'**
  String get basketballPositionPg;

  /// No description provided for @basketballPositionSg.
  ///
  /// In ar, this message translates to:
  /// **'مسدد خلفي'**
  String get basketballPositionSg;

  /// No description provided for @basketballPositionSf.
  ///
  /// In ar, this message translates to:
  /// **'لاعب ارتكاز صغير'**
  String get basketballPositionSf;

  /// No description provided for @basketballPositionPf.
  ///
  /// In ar, this message translates to:
  /// **'لاعب ارتكاز قوي'**
  String get basketballPositionPf;

  /// No description provided for @basketballPositionC.
  ///
  /// In ar, this message translates to:
  /// **'سنتر'**
  String get basketballPositionC;

  /// No description provided for @basketballPositionPgDesc.
  ///
  /// In ar, this message translates to:
  /// **'يقود الهجوم وينظم اللعب'**
  String get basketballPositionPgDesc;

  /// No description provided for @basketballPositionSgDesc.
  ///
  /// In ar, this message translates to:
  /// **'متخصص في التسديد من الخارج'**
  String get basketballPositionSgDesc;

  /// No description provided for @basketballPositionSfDesc.
  ///
  /// In ar, this message translates to:
  /// **'لاعب متنوع في الهجوم والدفاع'**
  String get basketballPositionSfDesc;

  /// No description provided for @basketballPositionPfDesc.
  ///
  /// In ar, this message translates to:
  /// **'قوة في الدفاع والريباوند'**
  String get basketballPositionPfDesc;

  /// No description provided for @basketballPositionCDesc.
  ///
  /// In ar, this message translates to:
  /// **'حماية السلة والريباوند'**
  String get basketballPositionCDesc;

  /// No description provided for @preferredFootLabel.
  ///
  /// In ar, this message translates to:
  /// **'القدم المفضلة'**
  String get preferredFootLabel;

  /// No description provided for @heightLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطول (سم)'**
  String get heightLabel;

  /// No description provided for @weightLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوزن (كجم)'**
  String get weightLabel;

  /// No description provided for @heightStatLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطول'**
  String get heightStatLabel;

  /// No description provided for @weightStatLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get weightStatLabel;

  /// No description provided for @currentStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة الحالية'**
  String get currentStatusLabel;

  /// No description provided for @currentClubLabel.
  ///
  /// In ar, this message translates to:
  /// **'النادي الحالي'**
  String get currentClubLabel;

  /// No description provided for @statusStatLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get statusStatLabel;

  /// No description provided for @preferredFootLeft.
  ///
  /// In ar, this message translates to:
  /// **'اليسرى'**
  String get preferredFootLeft;

  /// No description provided for @preferredFootRight.
  ///
  /// In ar, this message translates to:
  /// **'اليمنى'**
  String get preferredFootRight;

  /// No description provided for @preferredFootBoth.
  ///
  /// In ar, this message translates to:
  /// **'كلتاهما'**
  String get preferredFootBoth;

  /// No description provided for @aboutContactTitle.
  ///
  /// In ar, this message translates to:
  /// **'نبذة وتواصل'**
  String get aboutContactTitle;

  /// No description provided for @bioLabel.
  ///
  /// In ar, this message translates to:
  /// **'نبذة تعريفية'**
  String get bioLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneLabel;

  /// No description provided for @contactEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني للتواصل'**
  String get contactEmailLabel;

  /// No description provided for @whatsappLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الواتساب'**
  String get whatsappLabel;

  /// No description provided for @photosVideosTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصور والفيديوهات'**
  String get photosVideosTitle;

  /// No description provided for @addPhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addPhotoLabel;

  /// No description provided for @addVideoLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فيديو'**
  String get addVideoLabel;

  /// No description provided for @achievementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get achievementsTitle;

  /// No description provided for @noAchievementsYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أي إنجازات بعد.'**
  String get noAchievementsYet;

  /// No description provided for @addAchievementTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إنجاز'**
  String get addAchievementTooltip;

  /// No description provided for @editAchievementTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الإنجاز'**
  String get editAchievementTitle;

  /// No description provided for @addAchievementTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إنجاز'**
  String get addAchievementTitle;

  /// No description provided for @achievementTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get achievementTitleLabel;

  /// No description provided for @yearLabel.
  ///
  /// In ar, this message translates to:
  /// **'السنة'**
  String get yearLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get descriptionLabel;

  /// No description provided for @achievementValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوانًا وسنة صحيحة.'**
  String get achievementValidation;

  /// No description provided for @socialLinksTitle.
  ///
  /// In ar, this message translates to:
  /// **'روابط التواصل الاجتماعي'**
  String get socialLinksTitle;

  /// No description provided for @noSocialLinksYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أي روابط تواصل اجتماعي بعد.'**
  String get noSocialLinksYet;

  /// No description provided for @addSocialLinkTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إضافة رابط تواصل اجتماعي'**
  String get addSocialLinkTooltip;

  /// No description provided for @editSocialLinkTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل رابط التواصل الاجتماعي'**
  String get editSocialLinkTitle;

  /// No description provided for @addSocialLinkTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة رابط تواصل اجتماعي'**
  String get addSocialLinkTitle;

  /// No description provided for @platformLabel.
  ///
  /// In ar, this message translates to:
  /// **'المنصة'**
  String get platformLabel;

  /// No description provided for @platformHint.
  ///
  /// In ar, this message translates to:
  /// **'انستجرام، يوتيوب، إكس…'**
  String get platformHint;

  /// No description provided for @urlLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرابط'**
  String get urlLabel;

  /// No description provided for @socialLinkValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم المنصة والرابط.'**
  String get socialLinkValidation;

  /// No description provided for @visibilityTitle.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الملف الشخصي'**
  String get visibilityTitle;

  /// No description provided for @visibilityPublicDesc.
  ///
  /// In ar, this message translates to:
  /// **'ملفك الشخصي ظاهر للأندية في نتائج البحث.'**
  String get visibilityPublicDesc;

  /// No description provided for @visibilityPrivateDesc.
  ///
  /// In ar, this message translates to:
  /// **'ملفك الشخصي مخفي عن البحث والعرض العام.'**
  String get visibilityPrivateDesc;

  /// No description provided for @publicProfileLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملف شخصي عام'**
  String get publicProfileLabel;

  /// No description provided for @unnamedPlayer.
  ///
  /// In ar, this message translates to:
  /// **'لاعب بدون اسم'**
  String get unnamedPlayer;

  /// No description provided for @galleryTitle.
  ///
  /// In ar, this message translates to:
  /// **'معرض الصور'**
  String get galleryTitle;

  /// No description provided for @contactSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'التواصل'**
  String get contactSectionTitle;

  /// No description provided for @contactPhoneValue.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف: {value}'**
  String contactPhoneValue(String value);

  /// No description provided for @contactEmailValue.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني: {value}'**
  String contactEmailValue(String value);

  /// No description provided for @contactWhatsappValue.
  ///
  /// In ar, this message translates to:
  /// **'واتساب: {value}'**
  String contactWhatsappValue(String value);

  /// No description provided for @savePlayerTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حفظ اللاعب'**
  String get savePlayerTooltip;

  /// No description provided for @removeSavedTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المحفوظين'**
  String get removeSavedTooltip;

  /// No description provided for @contactWhatsappButton.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get contactWhatsappButton;

  /// No description provided for @contactEmailButton.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get contactEmailButton;

  /// No description provided for @contactCallButton.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get contactCallButton;

  /// No description provided for @myProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفي الشخصي'**
  String get myProfileTitle;

  /// No description provided for @clubInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'معلومات النادي'**
  String get clubInfoTitle;

  /// No description provided for @clubNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم النادي'**
  String get clubNameLabel;

  /// No description provided for @foundedYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة التأسيس'**
  String get foundedYearLabel;

  /// No description provided for @levelLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get levelLabel;

  /// No description provided for @clubLevelAmateur.
  ///
  /// In ar, this message translates to:
  /// **'هاوٍ'**
  String get clubLevelAmateur;

  /// No description provided for @clubLevelSemiProfessional.
  ///
  /// In ar, this message translates to:
  /// **'شبه محترف'**
  String get clubLevelSemiProfessional;

  /// No description provided for @clubLevelProfessional.
  ///
  /// In ar, this message translates to:
  /// **'محترف'**
  String get clubLevelProfessional;

  /// No description provided for @clubLevelLegacyValueHint.
  ///
  /// In ar, this message translates to:
  /// **'القيمة الحالية: {value}'**
  String clubLevelLegacyValueHint(String value);

  /// No description provided for @foundedStatLabel.
  ///
  /// In ar, this message translates to:
  /// **'التأسيس'**
  String get foundedStatLabel;

  /// No description provided for @clubLogoTitle.
  ///
  /// In ar, this message translates to:
  /// **'شعار النادي'**
  String get clubLogoTitle;

  /// No description provided for @uploadingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارِ الرفع…'**
  String get uploadingLabel;

  /// No description provided for @uploadLogoLabel.
  ///
  /// In ar, this message translates to:
  /// **'رفع الشعار'**
  String get uploadLogoLabel;

  /// No description provided for @clubPlayersTitle.
  ///
  /// In ar, this message translates to:
  /// **'لاعبو النادي'**
  String get clubPlayersTitle;

  /// No description provided for @clubPlayersAddPlayerLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة لاعب'**
  String get clubPlayersAddPlayerLabel;

  /// No description provided for @clubPlayersEmptyState.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أي لاعب بعد.'**
  String get clubPlayersEmptyState;

  /// No description provided for @clubPlayerAccountCreatedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء حساب اللاعب'**
  String get clubPlayerAccountCreatedTitle;

  /// No description provided for @clubPlayerUsernameValue.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم: {username}'**
  String clubPlayerUsernameValue(String username);

  /// No description provided for @clubPlayerPasswordValue.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور: {password}'**
  String clubPlayerPasswordValue(String password);

  /// No description provided for @clubPlayerDoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get clubPlayerDoneLabel;

  /// No description provided for @clubPlayerSelectCountryError.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدولة.'**
  String get clubPlayerSelectCountryError;

  /// No description provided for @clubPlayerFieldRequiredValidation.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get clubPlayerFieldRequiredValidation;

  /// No description provided for @clubPlayerFirstNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الأول'**
  String get clubPlayerFirstNameLabel;

  /// No description provided for @clubPlayerLastNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم العائلة'**
  String get clubPlayerLastNameLabel;

  /// No description provided for @clubPlayerCountryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get clubPlayerCountryLabel;

  /// No description provided for @clubPlayerPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get clubPlayerPhoneLabel;

  /// No description provided for @clubPlayerPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'بدون صفر في البداية'**
  String get clubPlayerPhoneHint;

  /// No description provided for @clubPlayerPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم غير صحيح'**
  String get clubPlayerPhoneInvalid;

  /// No description provided for @clubPlayerEmailOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني (اختياري)'**
  String get clubPlayerEmailOptionalLabel;

  /// No description provided for @clubPlayerDobValueLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد: {date}'**
  String clubPlayerDobValueLabel(String date);

  /// No description provided for @clubPlayerDobOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد (اختياري)'**
  String get clubPlayerDobOptionalLabel;

  /// No description provided for @clubPlayerNationalityOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجنسية (اختياري)'**
  String get clubPlayerNationalityOptionalLabel;

  /// No description provided for @clubPlayerCityOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة (اختياري)'**
  String get clubPlayerCityOptionalLabel;

  /// No description provided for @clubPlayerSportOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرياضة (اختياري)'**
  String get clubPlayerSportOptionalLabel;

  /// No description provided for @clubPlayerPositionOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'المركز (اختياري)'**
  String get clubPlayerPositionOptionalLabel;

  /// No description provided for @clubPlayerPreferredFootOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'القدم المفضلة (اختياري)'**
  String get clubPlayerPreferredFootOptionalLabel;

  /// No description provided for @clubPlayerHeightLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطول (سم)'**
  String get clubPlayerHeightLabel;

  /// No description provided for @clubPlayerWeightLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوزن (كجم)'**
  String get clubPlayerWeightLabel;

  /// No description provided for @clubPlayerBioOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'نبذة (اختياري)'**
  String get clubPlayerBioOptionalLabel;

  /// No description provided for @clubPlayerCreateAccountButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get clubPlayerCreateAccountButton;

  /// No description provided for @clubPlayerNextLabel.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get clubPlayerNextLabel;

  /// No description provided for @clubPlayerStepBasicInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الأساسية'**
  String get clubPlayerStepBasicInfoTitle;

  /// No description provided for @clubPlayerStepSportsInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الرياضية'**
  String get clubPlayerStepSportsInfoTitle;

  /// No description provided for @clubPlayerStepContactTitle.
  ///
  /// In ar, this message translates to:
  /// **'التواصل'**
  String get clubPlayerStepContactTitle;

  /// No description provided for @clubPlayerStepAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get clubPlayerStepAccountTitle;

  /// No description provided for @clubPlayerStepIndicatorLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String clubPlayerStepIndicatorLabel(int step, int total);

  /// No description provided for @clubPlayerReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة وإنشاء الحساب'**
  String get clubPlayerReviewTitle;

  /// No description provided for @clubPlayerReviewSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع البيانات أدناه، ثم أنشئ حساب اللاعب.'**
  String get clubPlayerReviewSubtitle;

  /// No description provided for @clubPlayerSendWhatsAppButton.
  ///
  /// In ar, this message translates to:
  /// **'إرسال عبر واتساب'**
  String get clubPlayerSendWhatsAppButton;

  /// No description provided for @clubPlayerResendCredentialsWhatsAppButton.
  ///
  /// In ar, this message translates to:
  /// **'إرسال بيانات الدخول عبر واتساب'**
  String get clubPlayerResendCredentialsWhatsAppButton;

  /// No description provided for @clubPlayerCredentialsWhatsAppMessage.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {firstName}، تم إنشاء حسابك في سبورت اكس هب من قبل نادي {clubName}.\nاسم المستخدم: {username}\nكلمة المرور: {password}\nيرجى تسجيل الدخول وتغيير كلمة المرور من الإعدادات.'**
  String clubPlayerCredentialsWhatsAppMessage(
    String firstName,
    String clubName,
    String username,
    String password,
  );

  /// No description provided for @clubDashboardTotalPlayersLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي اللاعبين'**
  String get clubDashboardTotalPlayersLabel;

  /// No description provided for @clubDashboardCompleteProfilesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملفات مكتملة'**
  String get clubDashboardCompleteProfilesLabel;

  /// No description provided for @clubDashboardIncompleteProfilesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملفات غير مكتملة'**
  String get clubDashboardIncompleteProfilesLabel;

  /// No description provided for @clubDashboardPercentOfRosterLabel.
  ///
  /// In ar, this message translates to:
  /// **'{percent}% من الإجمالي'**
  String clubDashboardPercentOfRosterLabel(int percent);

  /// No description provided for @clubHomeViewPublicProfileLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض الملف العام'**
  String get clubHomeViewPublicProfileLabel;

  /// No description provided for @clubDashboardRecentPlayersTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحدث اللاعبين المضافين'**
  String get clubDashboardRecentPlayersTitle;

  /// No description provided for @clubDashboardViewAllLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get clubDashboardViewAllLabel;

  /// No description provided for @clubDashboardEmptyStateHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول لاعب لناديك للبدء'**
  String get clubDashboardEmptyStateHint;

  /// No description provided for @clubDashboardAddedOnLabel.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف في {date}'**
  String clubDashboardAddedOnLabel(String date);

  /// No description provided for @clubDashboardFoundedLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأسس عام {year}'**
  String clubDashboardFoundedLabel(int year);

  /// No description provided for @clubDashboardCompletenessTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتمال الملفات الشخصية للاعبين'**
  String get clubDashboardCompletenessTitle;

  /// No description provided for @clubDashboardCompletenessMissingLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر نقصًا: {fields}'**
  String clubDashboardCompletenessMissingLabel(String fields);

  /// No description provided for @clubDashboardAddPlayerDescription.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حساب لاعب وأضفه إلى قائمة ناديك.'**
  String get clubDashboardAddPlayerDescription;

  /// No description provided for @clubDashboardMyPlayersDescription.
  ///
  /// In ar, this message translates to:
  /// **'اعرض قائمة لاعبي ناديك وأدرها.'**
  String get clubDashboardMyPlayersDescription;

  /// No description provided for @clubDashboardFindPlayersDescription.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف اللاعبين المتاحين على Sport X Hub.'**
  String get clubDashboardFindPlayersDescription;

  /// No description provided for @clubDashboardSavedPlayersDescription.
  ///
  /// In ar, this message translates to:
  /// **'راجع اللاعبين الذين قمت بحفظهم.'**
  String get clubDashboardSavedPlayersDescription;

  /// No description provided for @clubDashboardEditProfileDescription.
  ///
  /// In ar, this message translates to:
  /// **'حدّث الملف التعريفي العام لناديك.'**
  String get clubDashboardEditProfileDescription;

  /// No description provided for @clubPlayerEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات اللاعب'**
  String get clubPlayerEditTitle;

  /// No description provided for @clubPlayerViewAction.
  ///
  /// In ar, this message translates to:
  /// **'عرض الملف الشخصي'**
  String get clubPlayerViewAction;

  /// No description provided for @clubPlayerEditAction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get clubPlayerEditAction;

  /// No description provided for @clubPlayerRemoveAction.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من النادي'**
  String get clubPlayerRemoveAction;

  /// No description provided for @clubPlayerRemoveTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة هذا اللاعب من ناديك؟'**
  String get clubPlayerRemoveTitle;

  /// No description provided for @clubPlayerRemoveContent.
  ///
  /// In ar, this message translates to:
  /// **'سيظل حساب اللاعب متاحًا وملفه الشخصي كما هو — سيفقد ناديك فقط صلاحية إدارته.'**
  String get clubPlayerRemoveContent;

  /// No description provided for @clubPlayerRemoveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get clubPlayerRemoveConfirm;

  /// No description provided for @clubPlayerRemovedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تمت إزالة اللاعب من ناديك.'**
  String get clubPlayerRemovedMessage;

  /// No description provided for @clubPlayersSearchLabel.
  ///
  /// In ar, this message translates to:
  /// **'البحث بالاسم أو رقم الهاتف'**
  String get clubPlayersSearchLabel;

  /// No description provided for @clubPlayersAnyFilterOption.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get clubPlayersAnyFilterOption;

  /// No description provided for @clubPlayersSportFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرياضة'**
  String get clubPlayersSportFilterLabel;

  /// No description provided for @clubPlayersPositionFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'المركز'**
  String get clubPlayersPositionFilterLabel;

  /// No description provided for @clubPlayersBirthYearFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'مواليد'**
  String get clubPlayersBirthYearFilterLabel;

  /// No description provided for @clubPlayersNoSearchResults.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد لاعبون مطابقون لهذا البحث/الفلاتر.'**
  String get clubPlayersNoSearchResults;

  /// No description provided for @clubPlayersTableColumnPlayer.
  ///
  /// In ar, this message translates to:
  /// **'اللاعب'**
  String get clubPlayersTableColumnPlayer;

  /// No description provided for @clubPlayersTableColumnActions.
  ///
  /// In ar, this message translates to:
  /// **'الإجراءات'**
  String get clubPlayersTableColumnActions;

  /// No description provided for @clubPlayersTableColumnCompleteness.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get clubPlayersTableColumnCompleteness;

  /// No description provided for @clubPlayerProfileCompleteLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get clubPlayerProfileCompleteLabel;

  /// No description provided for @clubPlayerProfilePercentCompleteLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل بنسبة {percent}%'**
  String clubPlayerProfilePercentCompleteLabel(int percent);

  /// No description provided for @minAgeLabel.
  ///
  /// In ar, this message translates to:
  /// **'أقل عمر'**
  String get minAgeLabel;

  /// No description provided for @maxAgeLabel.
  ///
  /// In ar, this message translates to:
  /// **'أكبر عمر'**
  String get maxAgeLabel;

  /// No description provided for @minHeightLabel.
  ///
  /// In ar, this message translates to:
  /// **'أقل طول (سم)'**
  String get minHeightLabel;

  /// No description provided for @maxHeightLabel.
  ///
  /// In ar, this message translates to:
  /// **'أكبر طول (سم)'**
  String get maxHeightLabel;

  /// No description provided for @applyFiltersLabel.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق الفلاتر'**
  String get applyFiltersLabel;

  /// No description provided for @noSavedPlayers.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ أي لاعبين بعد.'**
  String get noSavedPlayers;

  /// No description provided for @settingsAccountGroup.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get settingsAccountGroup;

  /// No description provided for @settingsAppearanceGroup.
  ///
  /// In ar, this message translates to:
  /// **'المظهر واللغة'**
  String get settingsAppearanceGroup;

  /// No description provided for @signedInAs.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الدخول باسم {email}'**
  String signedInAs(String email);

  /// No description provided for @emailSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailSectionTitle;

  /// No description provided for @newEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني الجديد'**
  String get newEmailLabel;

  /// No description provided for @saveEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'حفظ البريد الإلكتروني'**
  String get saveEmailLabel;

  /// No description provided for @emailUpdatedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث البريد الإلكتروني.'**
  String get emailUpdatedMessage;

  /// No description provided for @passwordUpdatedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث كلمة المرور.'**
  String get passwordUpdatedMessage;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get currentPasswordLabel;

  /// No description provided for @changePasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePasswordLabel;

  /// No description provided for @deleteAccountLabel.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccountLabel;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف حسابك وكل البيانات المرتبطة به نهائيًا: البروفايل، والصور، والفيديوهات، والتعليقات، والإعجابات. لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور للتأكيد'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابك نهائيًا؟'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابي نهائيًا'**
  String get deleteAccountConfirmButton;

  /// No description provided for @playersClubsNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون والأندية'**
  String get playersClubsNavLabel;

  /// No description provided for @usersTabLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get usersTabLabel;

  /// No description provided for @deleteUserTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف المستخدم؟'**
  String get deleteUserTitle;

  /// No description provided for @deleteUserContent.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف {email} نهائيًا. لا يمكن التراجع عن هذا الإجراء.'**
  String deleteUserContent(String email);

  /// No description provided for @activateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get activateLabel;

  /// No description provided for @suspendLabel.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get suspendLabel;

  /// No description provided for @deleteUserTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف المستخدم'**
  String get deleteUserTooltip;

  /// No description provided for @noUsersFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستخدمون.'**
  String get noUsersFound;

  /// No description provided for @emailColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailColumnLabel;

  /// No description provided for @roleColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get roleColumnLabel;

  /// No description provided for @statusColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get statusColumnLabel;

  /// No description provided for @actionsColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإجراءات'**
  String get actionsColumnLabel;

  /// No description provided for @loadMoreLabel.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get loadMoreLabel;

  /// No description provided for @playersTabLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون'**
  String get playersTabLabel;

  /// No description provided for @clubsTabLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأندية'**
  String get clubsTabLabel;

  /// No description provided for @removePlayerProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة ملف اللاعب؟'**
  String get removePlayerProfileTitle;

  /// No description provided for @removePlayerProfileContent.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف ملف {name} نهائيًا، بما في ذلك صوره وفيديوهاته. لا يمكن التراجع عن هذا الإجراء.'**
  String removePlayerProfileContent(String name);

  /// No description provided for @thisPlayerFallback.
  ///
  /// In ar, this message translates to:
  /// **'هذا اللاعب'**
  String get thisPlayerFallback;

  /// No description provided for @removeProfileTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الملف الشخصي'**
  String get removeProfileTooltip;

  /// No description provided for @noPlayerProfilesFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملفات لاعبين.'**
  String get noPlayerProfilesFound;

  /// No description provided for @nameColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get nameColumnLabel;

  /// No description provided for @sportColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرياضة'**
  String get sportColumnLabel;

  /// No description provided for @positionColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'المركز'**
  String get positionColumnLabel;

  /// No description provided for @visibilityColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإظهار'**
  String get visibilityColumnLabel;

  /// No description provided for @unnamedShort.
  ///
  /// In ar, this message translates to:
  /// **'بدون اسم'**
  String get unnamedShort;

  /// No description provided for @removeClubProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة ملف النادي؟'**
  String get removeClubProfileTitle;

  /// No description provided for @removeClubProfileContent.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف ملف {name} نهائيًا، بما في ذلك شعاره. لا يمكن التراجع عن هذا الإجراء.'**
  String removeClubProfileContent(String name);

  /// No description provided for @thisClubFallback.
  ///
  /// In ar, this message translates to:
  /// **'هذا النادي'**
  String get thisClubFallback;

  /// No description provided for @noClubProfilesFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملفات أندية.'**
  String get noClubProfilesFound;

  /// No description provided for @playerProfileNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف الشخصي للاعب غير متاح.'**
  String get playerProfileNotAvailable;

  /// No description provided for @clubProfileNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف الشخصي للنادي غير متاح.'**
  String get clubProfileNotAvailable;

  /// No description provided for @moderatorColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'مشرف'**
  String get moderatorColumnLabel;

  /// No description provided for @verifiedColumnLabel.
  ///
  /// In ar, this message translates to:
  /// **'موثّق'**
  String get verifiedColumnLabel;

  /// No description provided for @statusActiveLabel.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get statusActiveLabel;

  /// No description provided for @statusSuspendedPermanentLabel.
  ///
  /// In ar, this message translates to:
  /// **'موقوف · دائم'**
  String get statusSuspendedPermanentLabel;

  /// No description provided for @statusSuspendedUntilLabel.
  ///
  /// In ar, this message translates to:
  /// **'موقوف · حتى {date}'**
  String statusSuspendedUntilLabel(String date);

  /// No description provided for @adminUsersTabPlayers.
  ///
  /// In ar, this message translates to:
  /// **'لاعبين'**
  String get adminUsersTabPlayers;

  /// No description provided for @adminUsersTabCoaches.
  ///
  /// In ar, this message translates to:
  /// **'مدربين'**
  String get adminUsersTabCoaches;

  /// No description provided for @adminUsersTabClubs.
  ///
  /// In ar, this message translates to:
  /// **'أندية'**
  String get adminUsersTabClubs;

  /// No description provided for @adminUsersTabPlatform.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المنصة'**
  String get adminUsersTabPlatform;

  /// No description provided for @adminOverviewRefreshTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get adminOverviewRefreshTooltip;

  /// No description provided for @adminOverviewRegisteredPlayers.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون المسجلون'**
  String get adminOverviewRegisteredPlayers;

  /// No description provided for @adminOverviewPlayersWithProfile.
  ///
  /// In ar, this message translates to:
  /// **'{count} لديهم ملف شخصي'**
  String adminOverviewPlayersWithProfile(int count);

  /// No description provided for @adminOverviewRegisteredClubs.
  ///
  /// In ar, this message translates to:
  /// **'الأندية المسجلة'**
  String get adminOverviewRegisteredClubs;

  /// No description provided for @adminOverviewClubsWithProfile.
  ///
  /// In ar, this message translates to:
  /// **'{count} لديها ملف شخصي'**
  String adminOverviewClubsWithProfile(int count);

  /// No description provided for @adminOverviewVerifiedClubs.
  ///
  /// In ar, this message translates to:
  /// **'الأندية الموثقة'**
  String get adminOverviewVerifiedClubs;

  /// No description provided for @adminOverviewCoaches.
  ///
  /// In ar, this message translates to:
  /// **'المدربون'**
  String get adminOverviewCoaches;

  /// No description provided for @adminOverviewTotalAccounts.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الحسابات'**
  String get adminOverviewTotalAccounts;

  /// No description provided for @adminOverviewSuspendedAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات الموقوفة'**
  String get adminOverviewSuspendedAccounts;

  /// No description provided for @adminOverviewModerators.
  ///
  /// In ar, this message translates to:
  /// **'المشرفون'**
  String get adminOverviewModerators;

  /// No description provided for @adminOverviewCommunityPosts.
  ///
  /// In ar, this message translates to:
  /// **'منشورات المجتمع'**
  String get adminOverviewCommunityPosts;

  /// No description provided for @adminOverviewHiddenPosts.
  ///
  /// In ar, this message translates to:
  /// **'{count} مخفي'**
  String adminOverviewHiddenPosts(int count);

  /// No description provided for @adminSuspendAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الحساب'**
  String get adminSuspendAccountTitle;

  /// No description provided for @adminSuspendAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يتمكن {email} من تسجيل الدخول.'**
  String adminSuspendAccountBody(String email);

  /// No description provided for @adminSuspendOneMonth.
  ///
  /// In ar, this message translates to:
  /// **'شهر واحد'**
  String get adminSuspendOneMonth;

  /// No description provided for @adminSuspendThreeMonths.
  ///
  /// In ar, this message translates to:
  /// **'3 أشهر'**
  String get adminSuspendThreeMonths;

  /// No description provided for @adminSuspendOneYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة واحدة'**
  String get adminSuspendOneYear;

  /// No description provided for @adminSuspendPermanent.
  ///
  /// In ar, this message translates to:
  /// **'دائم'**
  String get adminSuspendPermanent;

  /// No description provided for @adminSuspendPermanentHint.
  ///
  /// In ar, this message translates to:
  /// **'يبقى الحساب موقوفًا حتى يعيد الأدمن تفعيله.'**
  String get adminSuspendPermanentHint;

  /// No description provided for @adminSuspendReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'السبب (اختياري)'**
  String get adminSuspendReasonLabel;

  /// No description provided for @adminSuspendReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة داخلية — لا يراها المستخدم.'**
  String get adminSuspendReasonHint;

  /// No description provided for @adminStoreTabOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get adminStoreTabOverview;

  /// No description provided for @adminStoreTabProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get adminStoreTabProducts;

  /// No description provided for @adminStoreTabCategories.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get adminStoreTabCategories;

  /// No description provided for @adminStoreTabBanners.
  ///
  /// In ar, this message translates to:
  /// **'البانرات'**
  String get adminStoreTabBanners;

  /// No description provided for @adminStoreTabOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get adminStoreTabOrders;

  /// No description provided for @adminStoreTabDiscounts.
  ///
  /// In ar, this message translates to:
  /// **'الخصومات'**
  String get adminStoreTabDiscounts;

  /// No description provided for @adminStoreTabShipping.
  ///
  /// In ar, this message translates to:
  /// **'الشحن'**
  String get adminStoreTabShipping;

  /// No description provided for @adminStoreOrdersToday.
  ///
  /// In ar, this message translates to:
  /// **'طلبات اليوم'**
  String get adminStoreOrdersToday;

  /// No description provided for @adminStoreTakingsToday.
  ///
  /// In ar, this message translates to:
  /// **'إيرادات اليوم'**
  String get adminStoreTakingsToday;

  /// No description provided for @adminStoreTakingsHint.
  ///
  /// In ar, this message translates to:
  /// **'باستثناء الطلبات الملغاة'**
  String get adminStoreTakingsHint;

  /// No description provided for @adminStoreAwaitingYou.
  ///
  /// In ar, this message translates to:
  /// **'بانتظارك'**
  String get adminStoreAwaitingYou;

  /// No description provided for @adminStoreOutOfStock.
  ///
  /// In ar, this message translates to:
  /// **'نفدت الكمية'**
  String get adminStoreOutOfStock;

  /// No description provided for @adminStoreOutOfStockHint.
  ///
  /// In ar, this message translates to:
  /// **'معروض، لكن لا يوجد منه ما يُشترى'**
  String get adminStoreOutOfStockHint;

  /// No description provided for @adminStoreRunningLow.
  ///
  /// In ar, this message translates to:
  /// **'كمية منخفضة'**
  String get adminStoreRunningLow;

  /// No description provided for @adminStoreRunningLowHint.
  ///
  /// In ar, this message translates to:
  /// **'مقاس تبقّى منه 3 قطع أو أقل'**
  String get adminStoreRunningLowHint;

  /// No description provided for @adminStoreListedProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات المعروضة'**
  String get adminStoreListedProducts;

  /// No description provided for @adminBannersIntro.
  ///
  /// In ar, this message translates to:
  /// **'تظهر البانرات بالتناوب في الصفحة الرئيسية للمتجر بهذا الترتيب. لا يظهر البانر إلا بعد إضافة صورة سطح المكتب له.'**
  String get adminBannersIntro;

  /// No description provided for @adminBannerNew.
  ///
  /// In ar, this message translates to:
  /// **'بانر جديد'**
  String get adminBannerNew;

  /// No description provided for @adminBannerEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البانر'**
  String get adminBannerEdit;

  /// No description provided for @adminBannersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بانرات بعد — تظهر الصفحة الرئيسية بشريط علوي فارغ.'**
  String get adminBannersEmpty;

  /// No description provided for @adminBannerSlotDesktop.
  ///
  /// In ar, this message translates to:
  /// **'سطح المكتب'**
  String get adminBannerSlotDesktop;

  /// No description provided for @adminBannerSlotMobile.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل'**
  String get adminBannerSlotMobile;

  /// No description provided for @adminBannerFallsBackToDesktop.
  ///
  /// In ar, this message translates to:
  /// **'يعتمد على صورة سطح المكتب عند غيابه'**
  String get adminBannerFallsBackToDesktop;

  /// No description provided for @adminBannerNoDescription.
  ///
  /// In ar, this message translates to:
  /// **'بدون وصف'**
  String get adminBannerNoDescription;

  /// No description provided for @adminBannerOrderLabel.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب {order}'**
  String adminBannerOrderLabel(int order);

  /// No description provided for @adminBannerLinksToSuffix.
  ///
  /// In ar, this message translates to:
  /// **'  ·  يوجّه إلى {path}'**
  String adminBannerLinksToSuffix(String path);

  /// No description provided for @adminBannerNotOnStore.
  ///
  /// In ar, this message translates to:
  /// **'غير معروض في المتجر — {reason}'**
  String adminBannerNotOnStore(String reason);

  /// No description provided for @adminBannerSwitchOff.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف العرض'**
  String get adminBannerSwitchOff;

  /// No description provided for @adminBannerAlreadyOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقف بالفعل'**
  String get adminBannerAlreadyOff;

  /// No description provided for @adminBannerClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get adminBannerClear;

  /// No description provided for @adminBannerSaveFirstHint.
  ///
  /// In ar, this message translates to:
  /// **'احفظ البانر أولاً، ثم ارفع صوره من القائمة.'**
  String get adminBannerSaveFirstHint;

  /// No description provided for @adminDescriptionEn.
  ///
  /// In ar, this message translates to:
  /// **'الوصف (بالإنجليزية)'**
  String get adminDescriptionEn;

  /// No description provided for @adminDescriptionEnHelper.
  ///
  /// In ar, this message translates to:
  /// **'يُقرأ بواسطة قارئات الشاشة'**
  String get adminDescriptionEnHelper;

  /// No description provided for @adminDescriptionAr.
  ///
  /// In ar, this message translates to:
  /// **'الوصف (بالعربية)'**
  String get adminDescriptionAr;

  /// No description provided for @adminBannerLinkPathLabel.
  ///
  /// In ar, this message translates to:
  /// **'يوجّه إلى (اختياري)'**
  String get adminBannerLinkPathLabel;

  /// No description provided for @adminBannerLinkPathHelper.
  ///
  /// In ar, this message translates to:
  /// **'مسار داخل المتجر، مثل /c/men أو /p/black-shorts'**
  String get adminBannerLinkPathHelper;

  /// No description provided for @adminBannerLinkPathError.
  ///
  /// In ar, this message translates to:
  /// **'مسار يبدأ بـ / — وليس رابطًا كاملاً'**
  String get adminBannerLinkPathError;

  /// No description provided for @adminBannerOrderFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب'**
  String get adminBannerOrderFieldLabel;

  /// No description provided for @adminBannerOrderFieldHelper.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام الأصغر تظهر أولاً'**
  String get adminBannerOrderFieldHelper;

  /// No description provided for @adminWholeNumberError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صحيحًا'**
  String get adminWholeNumberError;

  /// No description provided for @adminActiveLabel.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل'**
  String get adminActiveLabel;

  /// No description provided for @adminCategoryOrderHint.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب هنا هو ترتيب ظهورها في قائمة المتجر.'**
  String get adminCategoryOrderHint;

  /// No description provided for @adminCategoryNew.
  ///
  /// In ar, this message translates to:
  /// **'قسم جديد'**
  String get adminCategoryNew;

  /// No description provided for @adminCategoryEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل القسم'**
  String get adminCategoryEdit;

  /// No description provided for @adminCategoriesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أقسام بعد.'**
  String get adminCategoriesEmpty;

  /// No description provided for @adminCategoryNoArabicNameSuffix.
  ///
  /// In ar, this message translates to:
  /// **'  ·  بدون اسم عربي'**
  String get adminCategoryNoArabicNameSuffix;

  /// No description provided for @adminCategoryHiddenSuffix.
  ///
  /// In ar, this message translates to:
  /// **'  ·  مخفي'**
  String get adminCategoryHiddenSuffix;

  /// No description provided for @adminSetImageTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تعيين صورة'**
  String get adminSetImageTooltip;

  /// No description provided for @adminCategoryNameEn.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (بالإنجليزية)'**
  String get adminCategoryNameEn;

  /// No description provided for @adminCategoryNameAr.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (بالعربية)'**
  String get adminCategoryNameAr;

  /// No description provided for @adminCategoryParentLabel.
  ///
  /// In ar, this message translates to:
  /// **'القسم الأب (اختياري)'**
  String get adminCategoryParentLabel;

  /// No description provided for @adminCategoryTopLevel.
  ///
  /// In ar, this message translates to:
  /// **'قسم رئيسي'**
  String get adminCategoryTopLevel;

  /// No description provided for @adminCategorySortOrderLabel.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب الظهور'**
  String get adminCategorySortOrderLabel;

  /// No description provided for @adminVisibleLabel.
  ///
  /// In ar, this message translates to:
  /// **'ظاهر'**
  String get adminVisibleLabel;

  /// No description provided for @adminCategoryVisibleHint.
  ///
  /// In ar, this message translates to:
  /// **'يظهر في قائمة المتجر'**
  String get adminCategoryVisibleHint;

  /// No description provided for @adminCategoryRenameHint.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التسمية لا تغيّر الرابط — يبقى المعرّف ثابتًا بعد الإنشاء حتى تستمر الروابط الحالية بالعمل.'**
  String get adminCategoryRenameHint;

  /// No description provided for @adminCouponsIntro.
  ///
  /// In ar, this message translates to:
  /// **'الخصومات تُطبّق على قيمة المنتجات، ولا تشمل رسوم الشحن أبدًا.'**
  String get adminCouponsIntro;

  /// No description provided for @adminCouponNewCode.
  ///
  /// In ar, this message translates to:
  /// **'كود جديد'**
  String get adminCouponNewCode;

  /// No description provided for @adminCouponEditCode.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الكود'**
  String get adminCouponEditCode;

  /// No description provided for @adminCouponsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أكواد خصم بعد.'**
  String get adminCouponsEmpty;

  /// No description provided for @adminCouponPercentOff.
  ///
  /// In ar, this message translates to:
  /// **'خصم {value}%'**
  String adminCouponPercentOff(int value);

  /// No description provided for @adminCouponAmountOff.
  ///
  /// In ar, this message translates to:
  /// **'خصم {amount}'**
  String adminCouponAmountOff(String amount);

  /// No description provided for @adminCouponLive.
  ///
  /// In ar, this message translates to:
  /// **'فعّال'**
  String get adminCouponLive;

  /// No description provided for @adminCouponOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get adminCouponOff;

  /// No description provided for @adminCouponUsedUp.
  ///
  /// In ar, this message translates to:
  /// **'نفد'**
  String get adminCouponUsedUp;

  /// No description provided for @adminCouponScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدول'**
  String get adminCouponScheduled;

  /// No description provided for @adminCouponExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهي'**
  String get adminCouponExpired;

  /// No description provided for @adminCouponMinBasket.
  ///
  /// In ar, this message translates to:
  /// **'أقل قيمة للسلة {amount}'**
  String adminCouponMinBasket(String amount);

  /// No description provided for @adminCouponUsedCount.
  ///
  /// In ar, this message translates to:
  /// **'استُخدم {count} مرة'**
  String adminCouponUsedCount(int count);

  /// No description provided for @adminCouponUsedOfMax.
  ///
  /// In ar, this message translates to:
  /// **'استُخدم {count} من {max}'**
  String adminCouponUsedOfMax(int count, int max);

  /// No description provided for @adminCouponFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {date}'**
  String adminCouponFrom(String date);

  /// No description provided for @adminCouponUntil.
  ///
  /// In ar, this message translates to:
  /// **'حتى {date}'**
  String adminCouponUntil(String date);

  /// No description provided for @adminCouponCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكود'**
  String get adminCouponCodeLabel;

  /// No description provided for @adminCouponCodeLockedHelper.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير كود مستخدم بالفعل من قبل العملاء'**
  String get adminCouponCodeLockedHelper;

  /// No description provided for @adminCouponCodeHelper.
  ///
  /// In ar, this message translates to:
  /// **'أحرف، أرقام وشرطات فقط'**
  String get adminCouponCodeHelper;

  /// No description provided for @adminCouponCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أحرف وأرقام وشرطات فقط'**
  String get adminCouponCodeInvalid;

  /// No description provided for @adminCouponKindLabel.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get adminCouponKindLabel;

  /// No description provided for @adminCouponPercentageOff.
  ///
  /// In ar, this message translates to:
  /// **'نسبة مئوية'**
  String get adminCouponPercentageOff;

  /// No description provided for @adminCouponFixedAmountOff.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ ثابت'**
  String get adminCouponFixedAmountOff;

  /// No description provided for @adminCouponPercentLabel.
  ///
  /// In ar, this message translates to:
  /// **'النسبة'**
  String get adminCouponPercentLabel;

  /// No description provided for @adminCouponAmountEgpLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ (جنيه)'**
  String get adminCouponAmountEgpLabel;

  /// No description provided for @adminCouponMinBasketLabel.
  ///
  /// In ar, this message translates to:
  /// **'أقل قيمة للسلة (جنيه، اختياري)'**
  String get adminCouponMinBasketLabel;

  /// No description provided for @adminCouponMinBasketHelper.
  ///
  /// In ar, this message translates to:
  /// **'تُقارن بقيمة المنتجات، قبل الشحن'**
  String get adminCouponMinBasketHelper;

  /// No description provided for @adminCouponAmountExample.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا مثل 500.00'**
  String get adminCouponAmountExample;

  /// No description provided for @adminCouponUsageLimitLabel.
  ///
  /// In ar, this message translates to:
  /// **'حد الاستخدام (اختياري)'**
  String get adminCouponUsageLimitLabel;

  /// No description provided for @adminCouponUsageLimitHelper.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغًا لاستخدام غير محدود'**
  String get adminCouponUsageLimitHelper;

  /// No description provided for @adminCouponUsageLimitError.
  ///
  /// In ar, this message translates to:
  /// **'رقم صحيح، 1 أو أكثر'**
  String get adminCouponUsageLimitError;

  /// No description provided for @adminCouponStartsLabel.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ (اختياري)'**
  String get adminCouponStartsLabel;

  /// No description provided for @adminCouponEndsLabel.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي (اختياري)'**
  String get adminCouponEndsLabel;

  /// No description provided for @adminCouponNotSet.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get adminCouponNotSet;

  /// No description provided for @adminCouponPickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخًا'**
  String get adminCouponPickDate;

  /// No description provided for @adminCouponActiveHint.
  ///
  /// In ar, this message translates to:
  /// **'الإيقاف يوقفه بغض النظر عن التواريخ'**
  String get adminCouponActiveHint;

  /// No description provided for @adminCouponPercentRangeError.
  ///
  /// In ar, this message translates to:
  /// **'نسبة صحيحة بين 1 و100'**
  String get adminCouponPercentRangeError;

  /// No description provided for @adminCouponAmountMinError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا مثل 50.00'**
  String get adminCouponAmountMinError;

  /// No description provided for @adminCouponEndAfterStartError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون تاريخ الانتهاء بعد تاريخ البدء.'**
  String get adminCouponEndAfterStartError;

  /// No description provided for @adminOrderStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get adminOrderStatusPending;

  /// No description provided for @adminOrderStatusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get adminOrderStatusConfirmed;

  /// No description provided for @adminOrderStatusShipped.
  ///
  /// In ar, this message translates to:
  /// **'تم الشحن'**
  String get adminOrderStatusShipped;

  /// No description provided for @adminOrderStatusDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التوصيل'**
  String get adminOrderStatusDelivered;

  /// No description provided for @adminOrderStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get adminOrderStatusCancelled;

  /// No description provided for @adminOrdersAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get adminOrdersAll;

  /// No description provided for @adminOrdersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات هنا.'**
  String get adminOrdersEmpty;

  /// No description provided for @adminOrderItemsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} قطعة'**
  String adminOrderItemsCount(int count);

  /// No description provided for @adminOrderGuestSuffix.
  ///
  /// In ar, this message translates to:
  /// **'  ·  زائر'**
  String get adminOrderGuestSuffix;

  /// No description provided for @adminOrderNotesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات: {notes}'**
  String adminOrderNotesLabel(String notes);

  /// No description provided for @adminOrderSummaryLine.
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي {subtotal}  ·  الشحن {shipping}  ·  الإجمالي {total}'**
  String adminOrderSummaryLine(String subtotal, String shipping, String total);

  /// No description provided for @adminOrderClosed.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب مغلق.'**
  String get adminOrderClosed;

  /// No description provided for @adminOrderMarkAs.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كـ {status}'**
  String adminOrderMarkAs(String status);

  /// No description provided for @adminOrderCancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب {orderNumber}؟'**
  String adminOrderCancelTitle(String orderNumber);

  /// No description provided for @adminOrderCancelBody.
  ///
  /// In ar, this message translates to:
  /// **'سترجع المنتجات إلى المخزون ولا يمكن إعادة فتح الطلب.'**
  String get adminOrderCancelBody;

  /// No description provided for @adminOrderKeepIt.
  ///
  /// In ar, this message translates to:
  /// **'التراجع'**
  String get adminOrderKeepIt;

  /// No description provided for @adminOrderCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get adminOrderCancelConfirm;

  /// No description provided for @adminProductSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن منتج'**
  String get adminProductSearchHint;

  /// No description provided for @adminProductNew.
  ///
  /// In ar, this message translates to:
  /// **'منتج جديد'**
  String get adminProductNew;

  /// No description provided for @adminProductsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات بعد.'**
  String get adminProductsEmpty;

  /// No description provided for @adminProductOptionsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} خيار'**
  String adminProductOptionsCount(int count);

  /// No description provided for @adminProductInStock.
  ///
  /// In ar, this message translates to:
  /// **'{count} بالمخزون'**
  String adminProductInStock(int count);

  /// No description provided for @adminProductUnlistedSuffix.
  ///
  /// In ar, this message translates to:
  /// **'  ·  غير معروض'**
  String get adminProductUnlistedSuffix;

  /// No description provided for @adminProductImagesTooltip.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get adminProductImagesTooltip;

  /// No description provided for @adminProductUnlistTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء العرض'**
  String get adminProductUnlistTooltip;

  /// No description provided for @adminProductAlreadyUnlisted.
  ///
  /// In ar, this message translates to:
  /// **'غير معروض بالفعل'**
  String get adminProductAlreadyUnlisted;

  /// No description provided for @adminProductUnlistTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء عرض المنتج؟'**
  String get adminProductUnlistTitle;

  /// No description provided for @adminProductUnlistBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف {title} عن الظهور في المتجر. الطلبات التي تتضمنه بالفعل لن تتأثر، ويمكنك إعادة عرضه لاحقًا.'**
  String adminProductUnlistBody(String title);

  /// No description provided for @adminProductUnlistConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء العرض'**
  String get adminProductUnlistConfirm;

  /// No description provided for @adminProductImagesTitle.
  ///
  /// In ar, this message translates to:
  /// **'صور — {title}'**
  String adminProductImagesTitle(String title);

  /// No description provided for @adminProductImagesHint.
  ///
  /// In ar, this message translates to:
  /// **'الصورة الأولى هي التي تظهر في بطاقات المنتج.'**
  String get adminProductImagesHint;

  /// No description provided for @adminProductNoImages.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صور بعد.'**
  String get adminProductNoImages;

  /// No description provided for @adminProductImageCardBadge.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة'**
  String get adminProductImageCardBadge;

  /// No description provided for @adminProductRemoveImageTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الصورة'**
  String get adminProductRemoveImageTooltip;

  /// No description provided for @adminCloseLabel.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get adminCloseLabel;

  /// No description provided for @adminUploadLabel.
  ///
  /// In ar, this message translates to:
  /// **'رفع'**
  String get adminUploadLabel;

  /// No description provided for @adminProductEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنتج'**
  String get adminProductEditTitle;

  /// No description provided for @adminProductTitleEn.
  ///
  /// In ar, this message translates to:
  /// **'العنوان (بالإنجليزية)'**
  String get adminProductTitleEn;

  /// No description provided for @adminProductTitleAr.
  ///
  /// In ar, this message translates to:
  /// **'العنوان (بالعربية)'**
  String get adminProductTitleAr;

  /// No description provided for @adminProductCategoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get adminProductCategoryLabel;

  /// No description provided for @adminProductCategoryHiddenSuffix.
  ///
  /// In ar, this message translates to:
  /// **'  (مخفي)'**
  String get adminProductCategoryHiddenSuffix;

  /// No description provided for @adminProductPickCategoryError.
  ///
  /// In ar, this message translates to:
  /// **'اختر قسمًا'**
  String get adminProductPickCategoryError;

  /// No description provided for @adminProductCategoriesFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الأقسام: {error}'**
  String adminProductCategoriesFailed(String error);

  /// No description provided for @adminProductPriceEgpLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر (جنيه)'**
  String get adminProductPriceEgpLabel;

  /// No description provided for @adminProductWasPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر قبل الخصم (جنيه، اختياري)'**
  String get adminProductWasPriceLabel;

  /// No description provided for @adminProductBadgeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الشارة'**
  String get adminProductBadgeLabel;

  /// No description provided for @adminProductBadgeNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get adminProductBadgeNone;

  /// No description provided for @adminProductBadgeNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get adminProductBadgeNew;

  /// No description provided for @adminProductBadgePreOrder.
  ///
  /// In ar, this message translates to:
  /// **'طلب مسبق'**
  String get adminProductBadgePreOrder;

  /// No description provided for @adminProductBadgeSale.
  ///
  /// In ar, this message translates to:
  /// **'تخفيض'**
  String get adminProductBadgeSale;

  /// No description provided for @adminProductFeaturedLabel.
  ///
  /// In ar, this message translates to:
  /// **'مميز'**
  String get adminProductFeaturedLabel;

  /// No description provided for @adminProductFeaturedHint.
  ///
  /// In ar, this message translates to:
  /// **'يظهر في الشريط الرئيسي'**
  String get adminProductFeaturedHint;

  /// No description provided for @adminProductListedLabel.
  ///
  /// In ar, this message translates to:
  /// **'معروض'**
  String get adminProductListedLabel;

  /// No description provided for @adminProductListedHint.
  ///
  /// In ar, this message translates to:
  /// **'ظاهر في المتجر'**
  String get adminProductListedHint;

  /// No description provided for @adminProductOptionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخيارات'**
  String get adminProductOptionsTitle;

  /// No description provided for @adminProductOptionsHint.
  ///
  /// In ar, this message translates to:
  /// **'لكل مقاس/لون مخزونه الخاص.'**
  String get adminProductOptionsHint;

  /// No description provided for @adminProductAddOption.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خيار'**
  String get adminProductAddOption;

  /// No description provided for @adminProductSizeLabel.
  ///
  /// In ar, this message translates to:
  /// **'المقاس'**
  String get adminProductSizeLabel;

  /// No description provided for @adminProductColourLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get adminProductColourLabel;

  /// No description provided for @adminProductSkuLabel.
  ///
  /// In ar, this message translates to:
  /// **'SKU'**
  String get adminProductSkuLabel;

  /// No description provided for @adminProductStockLabel.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get adminProductStockLabel;

  /// No description provided for @adminProductRemoveOptionTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الخيار'**
  String get adminProductRemoveOptionTooltip;

  /// No description provided for @adminProductPriceExample.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعرًا مثل 749.00'**
  String get adminProductPriceExample;

  /// No description provided for @adminProductWasPriceExample.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعرًا مثل 999.00'**
  String get adminProductWasPriceExample;

  /// No description provided for @adminProductWasPriceHigherError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون أعلى من السعر'**
  String get adminProductWasPriceHigherError;

  /// No description provided for @adminShippingIntro.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف محافظة يزيلها من صفحة إتمام الطلب. الطلبات التي وصلت إليها بالفعل تحتفظ برسومها.'**
  String get adminShippingIntro;

  /// No description provided for @adminShippingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محافظات بعد — شغّل seed الشحن على السيرفر.'**
  String get adminShippingEmpty;

  /// No description provided for @adminShippingFeeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرسوم (جنيه)'**
  String get adminShippingFeeLabel;

  /// No description provided for @adminShippingDeliverLabel.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get adminShippingDeliverLabel;

  /// No description provided for @adminShippingFeeExampleError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رسومًا مثل 65.00'**
  String get adminShippingFeeExampleError;

  /// No description provided for @adminShippingCitiesLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدن'**
  String get adminShippingCitiesLabel;

  /// No description provided for @adminShippingCitiesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مدن مُسعّرة لهذه المحافظة بعد — يتم استخدام رسم المحافظة.'**
  String get adminShippingCitiesEmpty;

  /// No description provided for @adminShippingAddCityLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مدينة'**
  String get adminShippingAddCityLabel;

  /// No description provided for @adminCityNameEnLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (إنجليزي)'**
  String get adminCityNameEnLabel;

  /// No description provided for @adminCityNameArLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (عربي)'**
  String get adminCityNameArLabel;

  /// No description provided for @adminCityCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكود'**
  String get adminCityCodeLabel;

  /// No description provided for @adminCityCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'حروف إنجليزية صغيرة وأرقام وشرطات فقط'**
  String get adminCityCodeHint;

  /// No description provided for @adminCityFormError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمًا وكودًا ورسومًا صحيحة'**
  String get adminCityFormError;

  /// No description provided for @dashboardWelcomeMessage.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بعودتك، {name}'**
  String dashboardWelcomeMessage(String name);

  /// No description provided for @dashboardWelcomeMessageNoName.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بعودتك'**
  String get dashboardWelcomeMessageNoName;

  /// No description provided for @dashboardProfileCompletionTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتمال الملف الشخصي'**
  String get dashboardProfileCompletionTitle;

  /// No description provided for @dashboardProfileCompletePercent.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل {percent}%'**
  String dashboardProfileCompletePercent(int percent);

  /// No description provided for @dashboardProfileCompleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'ملفك الشخصي مكتمل — عمل رائع.'**
  String get dashboardProfileCompleteMessage;

  /// No description provided for @dashboardMissingFieldsHint.
  ///
  /// In ar, this message translates to:
  /// **'أكمل هذه البيانات لتظهر لعدد أكبر من الأندية:'**
  String get dashboardMissingFieldsHint;

  /// No description provided for @dashboardStatSavedByClubs.
  ///
  /// In ar, this message translates to:
  /// **'أندية حفظت ملفك'**
  String get dashboardStatSavedByClubs;

  /// No description provided for @dashboardStatMedia.
  ///
  /// In ar, this message translates to:
  /// **'عناصر الوسائط'**
  String get dashboardStatMedia;

  /// No description provided for @dashboardStatAchievements.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get dashboardStatAchievements;

  /// No description provided for @dashboardQuickActionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات سريعة'**
  String get dashboardQuickActionsTitle;

  /// No description provided for @dashboardMissingProfilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة الملف الشخصي'**
  String get dashboardMissingProfilePhoto;

  /// No description provided for @dashboardMissingContact.
  ///
  /// In ar, this message translates to:
  /// **'بيانات التواصل'**
  String get dashboardMissingContact;

  /// No description provided for @noSportsInfoYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة معلومات رياضية بعد.'**
  String get noSportsInfoYet;

  /// No description provided for @profileCompletionLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتمال الملف الشخصي: {percent}%'**
  String profileCompletionLabel(int percent);

  /// No description provided for @fieldsRemainingHint.
  ///
  /// In ar, this message translates to:
  /// **'{count} حقول متبقية لإكمال ملفك الشخصي.'**
  String fieldsRemainingHint(int count);

  /// No description provided for @profilePhotoSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصورة الشخصية'**
  String get profilePhotoSectionTitle;

  /// No description provided for @changePhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get changePhotoLabel;

  /// No description provided for @uploadPhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'رفع صورة'**
  String get uploadPhotoLabel;

  /// No description provided for @saveAndViewProfileLabel.
  ///
  /// In ar, this message translates to:
  /// **'حفظ وعرض الملف الشخصي'**
  String get saveAndViewProfileLabel;

  /// No description provided for @profileSavedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الملف الشخصي.'**
  String get profileSavedMessage;

  /// No description provided for @communityNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'المجتمع'**
  String get communityNavLabel;

  /// No description provided for @communityEmptyState.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فيديوهات بعد لهذه الرياضة/الفئة.'**
  String get communityEmptyState;

  /// No description provided for @homeFeedEmptyState.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نشاط بعد في رياضتك. أول فيديو أو صورة تتنشر هتظهر هنا.'**
  String get homeFeedEmptyState;

  /// No description provided for @homeFeedNewPostTooltip.
  ///
  /// In ar, this message translates to:
  /// **'نشر صورة'**
  String get homeFeedNewPostTooltip;

  /// No description provided for @homeFeedNewPostTitle.
  ///
  /// In ar, this message translates to:
  /// **'نشر صورة'**
  String get homeFeedNewPostTitle;

  /// No description provided for @homeFeedChooseImageLabel.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة'**
  String get homeFeedChooseImageLabel;

  /// No description provided for @homeFeedCaptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصف (اختياري)'**
  String get homeFeedCaptionLabel;

  /// No description provided for @homeFeedSportLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرياضة'**
  String get homeFeedSportLabel;

  /// No description provided for @homeFeedPostButtonLabel.
  ///
  /// In ar, this message translates to:
  /// **'نشر'**
  String get homeFeedPostButtonLabel;

  /// No description provided for @homeFeedPostMissingImageError.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة قبل النشر.'**
  String get homeFeedPostMissingImageError;

  /// No description provided for @homeFeedPostMissingSportError.
  ///
  /// In ar, this message translates to:
  /// **'اختر الرياضة قبل النشر.'**
  String get homeFeedPostMissingSportError;

  /// No description provided for @homeFeedPostTooLargeError.
  ///
  /// In ar, this message translates to:
  /// **'حجم هذه الصورة أكبر من الحد المسموح به وهو {limit} ميجابايت. اختر ملفًا أصغر.'**
  String homeFeedPostTooLargeError(int limit);

  /// No description provided for @homeFeedPostSuccessMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم النشر بنجاح.'**
  String get homeFeedPostSuccessMessage;

  /// No description provided for @homeFeedComposerPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'بماذا تريد مشاركة النادي؟'**
  String get homeFeedComposerPlaceholder;

  /// No description provided for @homeFeedComposerPlaceholderPlayer.
  ///
  /// In ar, this message translates to:
  /// **'بماذا تريد مشاركته؟'**
  String get homeFeedComposerPlaceholderPlayer;

  /// No description provided for @homeFeedCreateFirstPostCta.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ أول منشور'**
  String get homeFeedCreateFirstPostCta;

  /// No description provided for @homeFeedTabAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get homeFeedTabAll;

  /// No description provided for @homeFeedTabPhotos.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get homeFeedTabPhotos;

  /// No description provided for @homeFeedTabVideos.
  ///
  /// In ar, this message translates to:
  /// **'الفيديوهات'**
  String get homeFeedTabVideos;

  /// No description provided for @homeFeedFilteredEmptyState.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء من هذا النوع بعد.'**
  String get homeFeedFilteredEmptyState;

  /// No description provided for @feedSharePostLabel.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get feedSharePostLabel;

  /// No description provided for @feedSharePostLinkCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رابط المنشور'**
  String get feedSharePostLinkCopied;

  /// No description provided for @feedLikeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إعجاب'**
  String get feedLikeTooltip;

  /// No description provided for @feedUnlikeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الإعجاب'**
  String get feedUnlikeTooltip;

  /// No description provided for @feedCommentsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get feedCommentsTooltip;

  /// No description provided for @feedLikeActionLabel.
  ///
  /// In ar, this message translates to:
  /// **'أعجبني'**
  String get feedLikeActionLabel;

  /// No description provided for @feedCommentActionLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعليق'**
  String get feedCommentActionLabel;

  /// No description provided for @feedLikesCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} إعجاب'**
  String feedLikesCountLabel(int count);

  /// No description provided for @feedCommentsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} تعليق'**
  String feedCommentsCountLabel(int count);

  /// No description provided for @feedCaptionShowMoreLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get feedCaptionShowMoreLabel;

  /// No description provided for @feedCaptionShowLessLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get feedCaptionShowLessLabel;

  /// No description provided for @feedPostOptionsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'خيارات المنشور'**
  String get feedPostOptionsTooltip;

  /// No description provided for @feedCopyPostLinkLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسخ رابط المنشور'**
  String get feedCopyPostLinkLabel;

  /// No description provided for @feedDeletePostLabel.
  ///
  /// In ar, this message translates to:
  /// **'حذف المنشور'**
  String get feedDeletePostLabel;

  /// No description provided for @feedHidePostLabel.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المنشور'**
  String get feedHidePostLabel;

  /// No description provided for @feedUnhidePostLabel.
  ///
  /// In ar, this message translates to:
  /// **'إظهار المنشور'**
  String get feedUnhidePostLabel;

  /// No description provided for @feedHiddenBadge.
  ///
  /// In ar, this message translates to:
  /// **'مخفي'**
  String get feedHiddenBadge;

  /// No description provided for @feedDeletePostConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا المنشور؟'**
  String get feedDeletePostConfirmTitle;

  /// No description provided for @feedDeletePostConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'هيتم حذف المنشور وصورته نهائيًا، ومش هينفع التراجع.'**
  String get feedDeletePostConfirmBody;

  /// No description provided for @feedPostDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المنشور.'**
  String get feedPostDeleted;

  /// No description provided for @feedPostHidden.
  ///
  /// In ar, this message translates to:
  /// **'تم إخفاء المنشور من الصفحة الرئيسية.'**
  String get feedPostHidden;

  /// No description provided for @feedPostUnhidden.
  ///
  /// In ar, this message translates to:
  /// **'المنشور ظاهر تاني.'**
  String get feedPostUnhidden;

  /// No description provided for @feedVerifiedClubTooltip.
  ///
  /// In ar, this message translates to:
  /// **'نادٍ معتمد'**
  String get feedVerifiedClubTooltip;

  /// No description provided for @feedPlayVideoLabel.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الفيديو'**
  String get feedPlayVideoLabel;

  /// No description provided for @moreNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get moreNavLabel;

  /// No description provided for @allCategoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allCategoryLabel;

  /// No description provided for @skillsSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهارات'**
  String get skillsSectionTitle;

  /// No description provided for @traitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'السمات'**
  String get traitsTitle;

  /// No description provided for @traitsCaption.
  ///
  /// In ar, this message translates to:
  /// **'بتزيد كل ما ترفع فيديوهات أكتر في المهارة دي — والفيديوهات اللي بتاخد لايكات أكتر بتزيد أسرع.'**
  String get traitsCaption;

  /// No description provided for @traitsFootballOnlyMessage.
  ///
  /// In ar, this message translates to:
  /// **'السمات متاحة حاليًا للاعبين كرة القدم بس.'**
  String get traitsFootballOnlyMessage;

  /// No description provided for @setSportFirstMessage.
  ///
  /// In ar, this message translates to:
  /// **'حدّد رياضتك في بروفايلك عشان تقدر تشوف الصفحة دي.'**
  String get setSportFirstMessage;

  /// No description provided for @videosEmptyState.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فيديوهات بعد في هذه الفئة.'**
  String get videosEmptyState;

  /// No description provided for @videoDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الفيديو؟'**
  String get videoDeleteTitle;

  /// No description provided for @videoDeleteContent.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن هذا الإجراء.'**
  String get videoDeleteContent;

  /// No description provided for @videoMakePrivate.
  ///
  /// In ar, this message translates to:
  /// **'جعله خاصًا'**
  String get videoMakePrivate;

  /// No description provided for @videoMakePublic.
  ///
  /// In ar, this message translates to:
  /// **'جعله عامًا'**
  String get videoMakePublic;

  /// No description provided for @videoEditTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العنوان'**
  String get videoEditTitleLabel;

  /// No description provided for @videoUploadTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فيديو'**
  String get videoUploadTitle;

  /// No description provided for @videoChooseFileLabel.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف فيديو'**
  String get videoChooseFileLabel;

  /// No description provided for @videoTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الفيديو (اختياري)'**
  String get videoTitleLabel;

  /// No description provided for @videoCategoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get videoCategoryLabel;

  /// No description provided for @videoCategoriesLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الفئات.'**
  String get videoCategoriesLoadError;

  /// No description provided for @videoVisibilityPublic.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get videoVisibilityPublic;

  /// No description provided for @videoVisibilityPrivate.
  ///
  /// In ar, this message translates to:
  /// **'خاص'**
  String get videoVisibilityPrivate;

  /// No description provided for @videoUploadButtonLabel.
  ///
  /// In ar, this message translates to:
  /// **'رفع'**
  String get videoUploadButtonLabel;

  /// No description provided for @videoUploadMissingFieldsError.
  ///
  /// In ar, this message translates to:
  /// **'اختر فيديو وفئة قبل الرفع.'**
  String get videoUploadMissingFieldsError;

  /// No description provided for @photoUploadTooLargeError.
  ///
  /// In ar, this message translates to:
  /// **'حجم هذه الصورة أكبر من الحد المسموح به وهو {limit} ميجابايت. اختر ملفًا أصغر.'**
  String photoUploadTooLargeError(int limit);

  /// No description provided for @videoUploadTooLargeError.
  ///
  /// In ar, this message translates to:
  /// **'حجم هذا الفيديو أكبر من الحد المسموح به وهو {limit} ميجابايت. اختر ملفًا أصغر.'**
  String videoUploadTooLargeError(int limit);

  /// No description provided for @videoUploadTimeoutError.
  ///
  /// In ar, this message translates to:
  /// **'استغرق الرفع وقتًا طويلاً وانتهت مهلته. تحقق من اتصالك وحاول مرة أخرى.'**
  String get videoUploadTimeoutError;

  /// No description provided for @videoPlaybackErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تشغيل هذا الفيديو.'**
  String get videoPlaybackErrorMessage;

  /// No description provided for @videoPlaybackRetryLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get videoPlaybackRetryLabel;

  /// No description provided for @videoPlaybackMuteTooltip.
  ///
  /// In ar, this message translates to:
  /// **'كتم الصوت'**
  String get videoPlaybackMuteTooltip;

  /// No description provided for @videoPlaybackUnmuteTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الصوت'**
  String get videoPlaybackUnmuteTooltip;

  /// No description provided for @videoCommentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get videoCommentsTitle;

  /// No description provided for @videoCommentsEmptyState.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تعليقات بعد. كن أول من يعلق.'**
  String get videoCommentsEmptyState;

  /// No description provided for @videoCommentHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقًا…'**
  String get videoCommentHint;

  /// No description provided for @videoCommentsLoadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get videoCommentsLoadMore;

  /// No description provided for @videoCommentDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف التعليق؟'**
  String get videoCommentDeleteTitle;

  /// No description provided for @videoCommentDeleteContent.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن هذا الإجراء.'**
  String get videoCommentDeleteContent;

  /// No description provided for @pageOfPagesLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page} من {lastPage}'**
  String pageOfPagesLabel(int page, int lastPage);

  /// No description provided for @communityActivityLabel.
  ///
  /// In ar, this message translates to:
  /// **'{total} فيديو في {sport}'**
  String communityActivityLabel(int total, String sport);

  /// No description provided for @invitationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدعوات'**
  String get invitationsTitle;

  /// No description provided for @invitationsReceivedTab.
  ///
  /// In ar, this message translates to:
  /// **'الواردة'**
  String get invitationsReceivedTab;

  /// No description provided for @invitationsSentTab.
  ///
  /// In ar, this message translates to:
  /// **'المُرسَلة'**
  String get invitationsSentTab;

  /// No description provided for @invitationsEmptyReceived.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دعوات بعد. طلبات الانضمام إلى ناديك ستظهر هنا.'**
  String get invitationsEmptyReceived;

  /// No description provided for @invitationsEmptySent.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرسل دعوة لأي لاعب بعد.'**
  String get invitationsEmptySent;

  /// No description provided for @invitationStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get invitationStatusPending;

  /// No description provided for @invitationStatusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'مقبولة'**
  String get invitationStatusAccepted;

  /// No description provided for @invitationStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get invitationStatusRejected;

  /// No description provided for @invitationStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get invitationStatusCancelled;

  /// No description provided for @invitationStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get invitationStatusExpired;

  /// No description provided for @invitationAcceptLabel.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get invitationAcceptLabel;

  /// No description provided for @invitationRejectLabel.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get invitationRejectLabel;

  /// No description provided for @invitationCancelInvitationLabel.
  ///
  /// In ar, this message translates to:
  /// **'سحب'**
  String get invitationCancelInvitationLabel;

  /// No description provided for @invitationViewProfileLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض الملف'**
  String get invitationViewProfileLabel;

  /// No description provided for @invitationRejectConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفض هذا الطلب؟'**
  String get invitationRejectConfirmTitle;

  /// No description provided for @invitationRejectConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن ذلك. يمكنه إرسال طلب جديد لاحقًا.'**
  String get invitationRejectConfirmBody;

  /// No description provided for @invitationCancelConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'سحب هذه الدعوة؟'**
  String get invitationCancelConfirmTitle;

  /// No description provided for @invitationCancelConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن ذلك. يمكنك دعوته مرة أخرى لاحقًا.'**
  String get invitationCancelConfirmBody;

  /// No description provided for @invitationAcceptedFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم القبول. انضم اللاعب إلى ناديك.'**
  String get invitationAcceptedFeedback;

  /// No description provided for @invitationRejectedFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب.'**
  String get invitationRejectedFeedback;

  /// No description provided for @invitationCancelledFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم سحب الدعوة.'**
  String get invitationCancelledFeedback;

  /// No description provided for @invitationSentFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الدعوة.'**
  String get invitationSentFeedback;

  /// No description provided for @invitationExpiresOn.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي في {date}'**
  String invitationExpiresOn(String date);

  /// No description provided for @invitePlayerLabel.
  ///
  /// In ar, this message translates to:
  /// **'دعوة إلى النادي'**
  String get invitePlayerLabel;

  /// No description provided for @invitePlayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعوة لاعب'**
  String get invitePlayerTitle;

  /// No description provided for @invitePlayerBody.
  ///
  /// In ar, this message translates to:
  /// **'ادعُ {name} للانضمام إلى ناديك. يمكنه القبول أو الرفض.'**
  String invitePlayerBody(String name);

  /// No description provided for @inviteLabel.
  ///
  /// In ar, this message translates to:
  /// **'دعوة'**
  String get inviteLabel;

  /// No description provided for @invitationMessageLabel.
  ///
  /// In ar, this message translates to:
  /// **'رسالة (اختياري)'**
  String get invitationMessageLabel;

  /// No description provided for @invitationMessageHint.
  ///
  /// In ar, this message translates to:
  /// **'اذكر سبب رغبتك في انضمامه.'**
  String get invitationMessageHint;

  /// No description provided for @inviteByCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعوة بالكود'**
  String get inviteByCodeTitle;

  /// No description provided for @inviteByCodeLookUpLabel.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get inviteByCodeLookUpLabel;

  /// No description provided for @playerCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود اللاعب'**
  String get playerCodeLabel;

  /// No description provided for @playerCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'PLY-000123'**
  String get playerCodeHint;

  /// No description provided for @playerCodeNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد لاعب عام بهذا الكود.'**
  String get playerCodeNotFound;

  /// No description provided for @clubCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود النادي'**
  String get clubCodeLabel;

  /// No description provided for @copyCodeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الكود'**
  String get copyCodeTooltip;

  /// No description provided for @publicCodeCopiedFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الكود'**
  String get publicCodeCopiedFeedback;

  /// No description provided for @clubDashboardInvitationsDescription.
  ///
  /// In ar, this message translates to:
  /// **'راجع طلبات الانضمام والدعوات التي أرسلتها.'**
  String get clubDashboardInvitationsDescription;

  /// No description provided for @playerInvitationsEmptyReceived.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دعوات بعد. الأندية التي تدعوك ستظهر هنا.'**
  String get playerInvitationsEmptyReceived;

  /// No description provided for @playerInvitationsEmptySent.
  ///
  /// In ar, this message translates to:
  /// **'لم تطلب الانضمام إلى أي نادٍ بعد.'**
  String get playerInvitationsEmptySent;

  /// No description provided for @requestToJoinLabel.
  ///
  /// In ar, this message translates to:
  /// **'طلب انضمام'**
  String get requestToJoinLabel;

  /// No description provided for @requestToJoinTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب الانضمام إلى النادي'**
  String get requestToJoinTitle;

  /// No description provided for @requestToJoinBody.
  ///
  /// In ar, this message translates to:
  /// **'اطلب من {name} ضمّك إلى الفريق. يمكنه القبول أو الرفض.'**
  String requestToJoinBody(String name);

  /// No description provided for @joinRequestSentFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب.'**
  String get joinRequestSentFeedback;

  /// No description provided for @joinByCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام بالكود'**
  String get joinByCodeTitle;

  /// No description provided for @clubCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'CLB-000123'**
  String get clubCodeHint;

  /// No description provided for @clubCodeNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نادٍ بهذا الكود.'**
  String get clubCodeNotFound;

  /// No description provided for @playerCodeShareHint.
  ///
  /// In ar, this message translates to:
  /// **'شاركه مع الأندية'**
  String get playerCodeShareHint;

  /// No description provided for @membershipJoinedOn.
  ///
  /// In ar, this message translates to:
  /// **'انضم في {date}'**
  String membershipJoinedOn(String date);

  /// No description provided for @clubMembersTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون ({count})'**
  String clubMembersTitle(int count);

  /// No description provided for @clubMembersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد لاعبون في هذا النادي بعد.'**
  String get clubMembersEmpty;

  /// No description provided for @clubProfileIncompleteNote.
  ///
  /// In ar, this message translates to:
  /// **'لم يُضف هذا النادي تفاصيله بعد.'**
  String get clubProfileIncompleteNote;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء بعد. عندما يراسلك نادٍ أو لاعب سيظهر هنا.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsUnreadOnlyLabel.
  ///
  /// In ar, this message translates to:
  /// **'غير المقروءة فقط'**
  String get notificationsUnreadOnlyLabel;

  /// No description provided for @notificationsMarkAllReadLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get notificationsMarkAllReadLabel;

  /// No description provided for @notificationsSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل الإشعارات'**
  String get notificationsSeeAll;

  /// No description provided for @notificationsUnreadLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{إشعار واحد غير مقروء} two{إشعاران غير مقروءين} few{{count} إشعارات غير مقروءة} many{{count} إشعارًا غير مقروء} other{{count} إشعار غير مقروء}}'**
  String notificationsUnreadLabel(int count);

  /// No description provided for @notificationInvitationFromClub.
  ///
  /// In ar, this message translates to:
  /// **'{name} دعاك للانضمام إلى النادي.'**
  String notificationInvitationFromClub(String name);

  /// No description provided for @notificationJoinRequestFromPlayer.
  ///
  /// In ar, this message translates to:
  /// **'{name} طلب الانضمام إلى ناديك.'**
  String notificationJoinRequestFromPlayer(String name);

  /// No description provided for @notificationInvitationAccepted.
  ///
  /// In ar, this message translates to:
  /// **'{name} قَبِل دعوتك.'**
  String notificationInvitationAccepted(String name);

  /// No description provided for @notificationInvitationRejected.
  ///
  /// In ar, this message translates to:
  /// **'{name} رفض دعوتك.'**
  String notificationInvitationRejected(String name);

  /// No description provided for @notificationEventScheduled.
  ///
  /// In ar, this message translates to:
  /// **'{name} سجّلك في {event} يوم {date} الساعة {time}.'**
  String notificationEventScheduled(
    String name,
    String event,
    String date,
    String time,
  );

  /// No description provided for @notificationEventScheduledShort.
  ///
  /// In ar, this message translates to:
  /// **'{name} سجّلك في {event}.'**
  String notificationEventScheduledShort(String name, String event);

  /// No description provided for @notificationOrderPlaced.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد {number} من {name} — {total}'**
  String notificationOrderPlaced(String name, String number, String total);

  /// No description provided for @unnamedCustomer.
  ///
  /// In ar, this message translates to:
  /// **'عميل'**
  String get unnamedCustomer;

  /// No description provided for @calendarEventTypeMatch.
  ///
  /// In ar, this message translates to:
  /// **'مباراة'**
  String get calendarEventTypeMatch;

  /// No description provided for @calendarEventTypeTraining.
  ///
  /// In ar, this message translates to:
  /// **'تدريب'**
  String get calendarEventTypeTraining;

  /// No description provided for @calendarEventTypeOther.
  ///
  /// In ar, this message translates to:
  /// **'نشاط'**
  String get calendarEventTypeOther;

  /// No description provided for @pushPromptTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلّي إشعارات تليفونك تنبّهك'**
  String get pushPromptTitle;

  /// No description provided for @pushPromptBody.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات ونبلّغك لحظة وصول أي دعوة — حتى والتطبيق مقفول.'**
  String get pushPromptBody;

  /// No description provided for @pushPromptEnableAction.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get pushPromptEnableAction;

  /// No description provided for @pushPromptInstallBody.
  ///
  /// In ar, this message translates to:
  /// **'على الآيفون، الإشعارات تعمل بعد إضافة التطبيق إلى الشاشة الرئيسية.'**
  String get pushPromptInstallBody;

  /// No description provided for @pushPromptInstallAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إلى الشاشة الرئيسية'**
  String get pushPromptInstallAction;

  /// No description provided for @pushInstallInstructions.
  ///
  /// In ar, this message translates to:
  /// **'اضغط زر المشاركة في Safari، ثم اختر «إضافة إلى الشاشة الرئيسية». افتح التطبيق من هناك وفعّل الإشعارات.'**
  String get pushInstallInstructions;

  /// No description provided for @pushEnabledFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل الإشعارات.'**
  String get pushEnabledFeedback;

  /// No description provided for @pushNotEnabledFeedback.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات ما اتفعّلتش. لسه تقدر تشوف كل حاجة هنا.'**
  String get pushNotEnabledFeedback;

  /// No description provided for @genericErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما. الرجاء المحاولة مرة أخرى.'**
  String get genericErrorMessage;

  /// No description provided for @retryButtonLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryButtonLabel;

  /// No description provided for @storeTitle.
  ///
  /// In ar, this message translates to:
  /// **'متجر سبورت اكس هب'**
  String get storeTitle;

  /// No description provided for @storeNavShop.
  ///
  /// In ar, this message translates to:
  /// **'تسوّق'**
  String get storeNavShop;

  /// No description provided for @storeNavCart.
  ///
  /// In ar, this message translates to:
  /// **'السلة'**
  String get storeNavCart;

  /// No description provided for @storeNavSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get storeNavSearch;

  /// No description provided for @storeNavOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get storeNavOrders;

  /// No description provided for @storeExitToApp.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى سبورت اكس هب'**
  String get storeExitToApp;

  /// No description provided for @storeShopBestSellers.
  ///
  /// In ar, this message translates to:
  /// **'تسوّق الأكثر مبيعاً'**
  String get storeShopBestSellers;

  /// No description provided for @storeNewArrivals.
  ///
  /// In ar, this message translates to:
  /// **'وصل حديثاً'**
  String get storeNewArrivals;

  /// No description provided for @storeFeatured.
  ///
  /// In ar, this message translates to:
  /// **'منتجات مختارة'**
  String get storeFeatured;

  /// No description provided for @storeShopByCategory.
  ///
  /// In ar, this message translates to:
  /// **'تسوّق حسب القسم'**
  String get storeShopByCategory;

  /// No description provided for @storeViewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get storeViewAll;

  /// No description provided for @storeBadgeNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get storeBadgeNew;

  /// No description provided for @storeBadgePreOrder.
  ///
  /// In ar, this message translates to:
  /// **'طلب مسبق'**
  String get storeBadgePreOrder;

  /// No description provided for @storeBadgeSale.
  ///
  /// In ar, this message translates to:
  /// **'تخفيض'**
  String get storeBadgeSale;

  /// No description provided for @storeSoldOut.
  ///
  /// In ar, this message translates to:
  /// **'نفدت الكمية'**
  String get storeSoldOut;

  /// No description provided for @storeAddToBag.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى السلة'**
  String get storeAddToBag;

  /// No description provided for @storeSelectSize.
  ///
  /// In ar, this message translates to:
  /// **'اختر المقاس'**
  String get storeSelectSize;

  /// No description provided for @storeSelectOption.
  ///
  /// In ar, this message translates to:
  /// **'اختر الخيار'**
  String get storeSelectOption;

  /// No description provided for @storeAddedToBag.
  ///
  /// In ar, this message translates to:
  /// **'تمت الإضافة إلى السلة'**
  String get storeAddedToBag;

  /// No description provided for @storeSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن منتج'**
  String get storeSearchHint;

  /// No description provided for @storeAllProducts.
  ///
  /// In ar, this message translates to:
  /// **'كل المنتجات'**
  String get storeAllProducts;

  /// No description provided for @storeAllInCategory.
  ///
  /// In ar, this message translates to:
  /// **'كل {category}'**
  String storeAllInCategory(String category);

  /// No description provided for @storeNoProducts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات مطابقة.'**
  String get storeNoProducts;

  /// No description provided for @storeSortNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get storeSortNewest;

  /// No description provided for @storeSortPriceAsc.
  ///
  /// In ar, this message translates to:
  /// **'السعر: من الأقل'**
  String get storeSortPriceAsc;

  /// No description provided for @storeSortPriceDesc.
  ///
  /// In ar, this message translates to:
  /// **'السعر: من الأعلى'**
  String get storeSortPriceDesc;

  /// No description provided for @storeCartEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سلتك فارغة.'**
  String get storeCartEmpty;

  /// No description provided for @storeCartContinueShopping.
  ///
  /// In ar, this message translates to:
  /// **'تابع التسوّق'**
  String get storeCartContinueShopping;

  /// No description provided for @storeSubtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي'**
  String get storeSubtotal;

  /// No description provided for @storeShippingFee.
  ///
  /// In ar, this message translates to:
  /// **'الشحن'**
  String get storeShippingFee;

  /// No description provided for @storeTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get storeTotal;

  /// No description provided for @storeCheckout.
  ///
  /// In ar, this message translates to:
  /// **'إتمام الطلب'**
  String get storeCheckout;

  /// No description provided for @storeCheckoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الشحن'**
  String get storeCheckoutTitle;

  /// No description provided for @storeFullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكامل'**
  String get storeFullNameLabel;

  /// No description provided for @storePhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get storePhoneLabel;

  /// No description provided for @storeEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get storeEmailLabel;

  /// No description provided for @storeGovernorateLabel.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get storeGovernorateLabel;

  /// No description provided for @storeCityLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة / المنطقة'**
  String get storeCityLabel;

  /// No description provided for @storeStreetLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالتفصيل'**
  String get storeStreetLabel;

  /// No description provided for @storeNotesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات للتوصيل (اختياري)'**
  String get storeNotesLabel;

  /// No description provided for @storePaymentCod.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عند الاستلام'**
  String get storePaymentCod;

  /// No description provided for @storePlaceOrder.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب'**
  String get storePlaceOrder;

  /// No description provided for @storeRequiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get storeRequiredField;

  /// No description provided for @storeInvalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم موبايل مصري صحيح'**
  String get storeInvalidPhone;

  /// No description provided for @storeInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً إلكترونياً صحيحاً'**
  String get storeInvalidEmail;

  /// No description provided for @storeShippingCalculatedAtCheckout.
  ///
  /// In ar, this message translates to:
  /// **'يُحسب الشحن حسب المحافظة'**
  String get storeShippingCalculatedAtCheckout;

  /// No description provided for @storeOrderPlaced.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلبك'**
  String get storeOrderPlaced;

  /// No description provided for @storeOrderNumberIs.
  ///
  /// In ar, this message translates to:
  /// **'رقم طلبك'**
  String get storeOrderNumberIs;

  /// No description provided for @storeGuestKeepNumber.
  ///
  /// In ar, this message translates to:
  /// **'احتفظ برقم الطلب — هتحتاجه أنت وبريدك الإلكتروني عشان تتابع الطلب.'**
  String get storeGuestKeepNumber;

  /// No description provided for @storeTrackOrder.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع طلبك'**
  String get storeTrackOrder;

  /// No description provided for @storeTrackOrderNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get storeTrackOrderNumberLabel;

  /// No description provided for @storeTrackSubmit.
  ///
  /// In ar, this message translates to:
  /// **'عرض الطلب'**
  String get storeTrackSubmit;

  /// No description provided for @storeOrderNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم نعثر على طلب بهذا الرقم والبريد الإلكتروني.'**
  String get storeOrderNotFound;

  /// No description provided for @storeStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get storeStatusPending;

  /// No description provided for @storeStatusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم التأكيد'**
  String get storeStatusConfirmed;

  /// No description provided for @storeStatusShipped.
  ///
  /// In ar, this message translates to:
  /// **'تم الشحن'**
  String get storeStatusShipped;

  /// No description provided for @storeStatusDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get storeStatusDelivered;

  /// No description provided for @storeStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get storeStatusCancelled;

  /// No description provided for @storeNoOrders.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد.'**
  String get storeNoOrders;

  /// No description provided for @storeQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get storeQuantity;

  /// No description provided for @storeRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get storeRemove;

  /// No description provided for @storeFreeShipping.
  ///
  /// In ar, this message translates to:
  /// **'شحن سريع'**
  String get storeFreeShipping;

  /// No description provided for @storeSupport.
  ///
  /// In ar, this message translates to:
  /// **'دعم على مدار اليوم'**
  String get storeSupport;

  /// No description provided for @storeReturns.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع خلال ١٤ يوم'**
  String get storeReturns;

  /// No description provided for @storeSecurePayment.
  ///
  /// In ar, this message translates to:
  /// **'دفع آمن'**
  String get storeSecurePayment;

  /// No description provided for @storeBackToStore.
  ///
  /// In ar, this message translates to:
  /// **'العودة للمتجر'**
  String get storeBackToStore;

  /// No description provided for @storePreviousPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة السابقة'**
  String get storePreviousPage;

  /// No description provided for @storeNextPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get storeNextPage;

  /// No description provided for @dashboardAdminStore.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get dashboardAdminStore;

  /// No description provided for @dashboardAdminOverview.
  ///
  /// In ar, this message translates to:
  /// **'الأدمن — نظرة عامة'**
  String get dashboardAdminOverview;

  /// No description provided for @calendarNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقويم'**
  String get calendarNavLabel;

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر السابق'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر التالي'**
  String get calendarNextMonth;

  /// No description provided for @storeNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get storeNavLabel;

  /// No description provided for @storeCouponLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود الخصم'**
  String get storeCouponLabel;

  /// No description provided for @storeCouponApply.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق'**
  String get storeCouponApply;

  /// No description provided for @storeCouponRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الكود'**
  String get storeCouponRemove;

  /// No description provided for @storeDiscount.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get storeDiscount;

  /// No description provided for @storeCouponApplied.
  ///
  /// In ar, this message translates to:
  /// **'تم تطبيق الكود'**
  String get storeCouponApplied;

  /// No description provided for @brandTagline.
  ///
  /// In ar, this message translates to:
  /// **'معاً نصنع جيلاً أقوى'**
  String get brandTagline;

  /// No description provided for @brandMotto.
  ///
  /// In ar, this message translates to:
  /// **'الانضباط اليوم يصنع أبطال الغد'**
  String get brandMotto;

  /// No description provided for @sidebarPromoText.
  ///
  /// In ar, this message translates to:
  /// **'رياضة\nشخصية أفضل\nمستقبل أقوى'**
  String get sidebarPromoText;

  /// No description provided for @sidebarPromoAction.
  ///
  /// In ar, this message translates to:
  /// **'معاً نحو القمة'**
  String get sidebarPromoAction;

  /// No description provided for @roleCoach.
  ///
  /// In ar, this message translates to:
  /// **'مدرب'**
  String get roleCoach;

  /// No description provided for @coachMyCvNav.
  ///
  /// In ar, this message translates to:
  /// **'سيرتي الذاتية'**
  String get coachMyCvNav;

  /// No description provided for @coachMyClubsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنديتي'**
  String get coachMyClubsTitle;

  /// No description provided for @coachProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف المدرب'**
  String get coachProfileTitle;

  /// No description provided for @coachEditCv.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السيرة الذاتية'**
  String get coachEditCv;

  /// No description provided for @coachCvCompletion.
  ///
  /// In ar, this message translates to:
  /// **'اكتمال السيرة الذاتية {percent}%'**
  String coachCvCompletion(int percent);

  /// No description provided for @coachVisibilityPublicDesc.
  ///
  /// In ar, this message translates to:
  /// **'ملفك ظاهر للأندية ويمكنهم دعوتك بكودك.'**
  String get coachVisibilityPublicDesc;

  /// No description provided for @coachVisibilityPrivateDesc.
  ///
  /// In ar, this message translates to:
  /// **'ملفك مخفي، ولا يمكن دعوتك بالكود.'**
  String get coachVisibilityPrivateDesc;

  /// No description provided for @coachAboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'نبذة'**
  String get coachAboutTitle;

  /// No description provided for @coachCurrentClubsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأندية الحالية'**
  String get coachCurrentClubsTitle;

  /// No description provided for @coachExperienceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخبرات'**
  String get coachExperienceTitle;

  /// No description provided for @coachQualificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشهادات والمؤهلات'**
  String get coachQualificationsTitle;

  /// No description provided for @coachCertificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشهادات والرخص'**
  String get coachCertificationsTitle;

  /// No description provided for @coachSkillsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات والمهارات'**
  String get coachSkillsTitle;

  /// No description provided for @coachSpecialtiesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات'**
  String get coachSpecialtiesLabel;

  /// No description provided for @coachFormationsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخطط المفضلة'**
  String get coachFormationsLabel;

  /// No description provided for @coachFormationsHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 4-3-3، 4-2-3-1'**
  String get coachFormationsHint;

  /// No description provided for @coachLanguagesLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغات'**
  String get coachLanguagesLabel;

  /// No description provided for @coachTagsHint.
  ///
  /// In ar, this message translates to:
  /// **'افصل بين القيم بفاصلة'**
  String get coachTagsHint;

  /// No description provided for @coachEducationLabel.
  ///
  /// In ar, this message translates to:
  /// **'المؤهل الدراسي'**
  String get coachEducationLabel;

  /// No description provided for @coachToDate.
  ///
  /// In ar, this message translates to:
  /// **'حتى الآن'**
  String get coachToDate;

  /// No description provided for @coachYearsOfExperience.
  ///
  /// In ar, this message translates to:
  /// **'{years} سنة خبرة'**
  String coachYearsOfExperience(int years);

  /// No description provided for @coachYearsOfExperienceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنوات الخبرة'**
  String get coachYearsOfExperienceLabel;

  /// No description provided for @coachYearsValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عدد سنوات صحيح.'**
  String get coachYearsValidation;

  /// No description provided for @coachCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود المدرب'**
  String get coachCodeLabel;

  /// No description provided for @coachUnnamed.
  ///
  /// In ar, this message translates to:
  /// **'مدرب'**
  String get coachUnnamed;

  /// No description provided for @coachUnnamedClub.
  ///
  /// In ar, this message translates to:
  /// **'نادي'**
  String get coachUnnamedClub;

  /// No description provided for @coachNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على هذا المدرب.'**
  String get coachNotFound;

  /// No description provided for @coachInviteToClub.
  ///
  /// In ar, this message translates to:
  /// **'دعوة للانضمام لناديّ'**
  String get coachInviteToClub;

  /// No description provided for @coachBasicsTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الأساسية'**
  String get coachBasicsTitle;

  /// No description provided for @coachHeadlineLabel.
  ///
  /// In ar, this message translates to:
  /// **'المسمى الوظيفي'**
  String get coachHeadlineLabel;

  /// No description provided for @coachHeadlineHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مدرب أول، مدرب حراس مرمى'**
  String get coachHeadlineHint;

  /// No description provided for @coachSavedFeedback.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ.'**
  String get coachSavedFeedback;

  /// No description provided for @coachAddEntry.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get coachAddEntry;

  /// No description provided for @coachNoExperience.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف خبرات بعد.'**
  String get coachNoExperience;

  /// No description provided for @coachNoCertifications.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف شهادات بعد.'**
  String get coachNoCertifications;

  /// No description provided for @coachClubNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get coachClubNameLabel;

  /// No description provided for @coachRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوظيفة'**
  String get coachRoleLabel;

  /// No description provided for @coachStartYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'من سنة'**
  String get coachStartYearLabel;

  /// No description provided for @coachEndYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'إلى سنة (اتركه فارغًا إن كنت مستمرًا)'**
  String get coachEndYearLabel;

  /// No description provided for @coachCertificationNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الشهادة'**
  String get coachCertificationNameLabel;

  /// No description provided for @coachIssuerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجهة المانحة'**
  String get coachIssuerLabel;

  /// No description provided for @coachRequiredField.
  ///
  /// In ar, this message translates to:
  /// **'الحقل \"{field}\" مطلوب.'**
  String coachRequiredField(String field);

  /// No description provided for @coachYearValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سنة صحيحة في \"{field}\".'**
  String coachYearValidation(String field);

  /// No description provided for @coachSendLabel.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get coachSendLabel;

  /// No description provided for @coachNoReceivedInvitations.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دعوات واردة.'**
  String get coachNoReceivedInvitations;

  /// No description provided for @coachNoSentInvitations.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دعوات مُرسلة قيد الانتظار.'**
  String get coachNoSentInvitations;

  /// No description provided for @coachPendingSentTitle.
  ///
  /// In ar, this message translates to:
  /// **'المُرسلة (قيد الانتظار)'**
  String get coachPendingSentTitle;

  /// No description provided for @coachNoClubsYet.
  ///
  /// In ar, this message translates to:
  /// **'لست مرتبطًا بأي نادٍ بعد. اطلب الانضمام بكود النادي أو انتظر دعوة.'**
  String get coachNoClubsYet;

  /// No description provided for @coachJoinClubByCode.
  ///
  /// In ar, this message translates to:
  /// **'طلب انضمام بكود النادي'**
  String get coachJoinClubByCode;

  /// No description provided for @coachActiveClub.
  ///
  /// In ar, this message translates to:
  /// **'النادي الحالي'**
  String get coachActiveClub;

  /// No description provided for @coachSwitchToClub.
  ///
  /// In ar, this message translates to:
  /// **'العمل لهذا النادي'**
  String get coachSwitchToClub;

  /// No description provided for @coachYourPermissions.
  ///
  /// In ar, this message translates to:
  /// **'صلاحياتك في هذا النادي'**
  String get coachYourPermissions;

  /// No description provided for @coachLeaveClub.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة النادي'**
  String get coachLeaveClub;

  /// No description provided for @coachLeaveClubConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد مغادرة هذا النادي؟'**
  String get coachLeaveClubConfirm;

  /// No description provided for @coachPermViewSquad.
  ///
  /// In ar, this message translates to:
  /// **'عرض اللاعبين'**
  String get coachPermViewSquad;

  /// No description provided for @coachPermViewContacts.
  ///
  /// In ar, this message translates to:
  /// **'عرض بيانات تواصل اللاعبين'**
  String get coachPermViewContacts;

  /// No description provided for @coachPermManageCalendar.
  ///
  /// In ar, this message translates to:
  /// **'إدارة التقويم (إنشاء وحذف المواعيد)'**
  String get coachPermManageCalendar;

  /// No description provided for @coachPermManageLineup.
  ///
  /// In ar, this message translates to:
  /// **'إدارة التشكيلة والإحصائيات'**
  String get coachPermManageLineup;

  /// No description provided for @coachPermInvitePlayers.
  ///
  /// In ar, this message translates to:
  /// **'دعوة اللاعبين وقبول طلباتهم'**
  String get coachPermInvitePlayers;

  /// No description provided for @coachPermCreatePlayers.
  ///
  /// In ar, this message translates to:
  /// **'إضافة لاعبين جدد'**
  String get coachPermCreatePlayers;

  /// No description provided for @coachPermManagePlayers.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات اللاعبين'**
  String get coachPermManagePlayers;

  /// No description provided for @coachPermEditClubProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل ملف النادي'**
  String get coachPermEditClubProfile;

  /// No description provided for @coachPermRemoveMembers.
  ///
  /// In ar, this message translates to:
  /// **'إزالة لاعبين من النادي'**
  String get coachPermRemoveMembers;

  /// No description provided for @clubCoachesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المدربون'**
  String get clubCoachesTitle;

  /// No description provided for @clubNoCoachesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مدربون في ناديك بعد. ادعُ مدربًا بكوده.'**
  String get clubNoCoachesYet;

  /// No description provided for @clubInviteCoachByCode.
  ///
  /// In ar, this message translates to:
  /// **'دعوة مدرب بالكود'**
  String get clubInviteCoachByCode;

  /// No description provided for @clubCoachPermissionCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} صلاحيات'**
  String clubCoachPermissionCount(int count);

  /// No description provided for @clubEditPermissions.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصلاحيات'**
  String get clubEditPermissions;

  /// No description provided for @clubRemoveCoach.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من النادي'**
  String get clubRemoveCoach;

  /// No description provided for @clubRemoveCoachConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إزالة {name} من طاقم النادي؟'**
  String clubRemoveCoachConfirm(String name);

  /// No description provided for @clubPermissionsFor.
  ///
  /// In ar, this message translates to:
  /// **'صلاحيات {name}'**
  String clubPermissionsFor(String name);

  /// No description provided for @clubAllPermissions.
  ///
  /// In ar, this message translates to:
  /// **'كل صلاحيات مدير النادي'**
  String get clubAllPermissions;

  /// No description provided for @notificationJoinRequestFromCoach.
  ///
  /// In ar, this message translates to:
  /// **'المدرب {name} يطلب الانضمام لناديك'**
  String notificationJoinRequestFromCoach(String name);

  /// No description provided for @dashboardAdminSiteSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الموقع'**
  String get dashboardAdminSiteSettings;

  /// No description provided for @adminSiteSettingsIntro.
  ///
  /// In ar, this message translates to:
  /// **'الروابط وبيانات التواصل اللي بتظهر على sportxhup.com. سيب الخانة فاضية علشان تختفي من الموقع.'**
  String get adminSiteSettingsIntro;

  /// No description provided for @adminSiteSettingsSocialSection.
  ///
  /// In ar, this message translates to:
  /// **'السوشيال ميديا'**
  String get adminSiteSettingsSocialSection;

  /// No description provided for @adminSiteSettingsContactSection.
  ///
  /// In ar, this message translates to:
  /// **'التواصل'**
  String get adminSiteSettingsContactSection;

  /// No description provided for @adminSiteSettingsWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'رقم الواتساب'**
  String get adminSiteSettingsWhatsapp;

  /// No description provided for @adminSiteSettingsEmail.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل'**
  String get adminSiteSettingsEmail;

  /// No description provided for @adminSiteSettingsPhones.
  ///
  /// In ar, this message translates to:
  /// **'أرقام التليفون'**
  String get adminSiteSettingsPhones;

  /// No description provided for @adminSiteSettingsPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوصف (اختياري)'**
  String get adminSiteSettingsPhoneLabel;

  /// No description provided for @adminSiteSettingsPhoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get adminSiteSettingsPhoneNumber;

  /// No description provided for @adminSiteSettingsAddPhone.
  ///
  /// In ar, this message translates to:
  /// **'إضافة رقم'**
  String get adminSiteSettingsAddPhone;

  /// No description provided for @adminSiteSettingsRemovePhone.
  ///
  /// In ar, this message translates to:
  /// **'حذف الرقم'**
  String get adminSiteSettingsRemovePhone;

  /// No description provided for @adminSiteSettingsAppSection.
  ///
  /// In ar, this message translates to:
  /// **'تحميل التطبيق'**
  String get adminSiteSettingsAppSection;

  /// No description provided for @adminSiteSettingsGooglePlay.
  ///
  /// In ar, this message translates to:
  /// **'رابط Google Play'**
  String get adminSiteSettingsGooglePlay;

  /// No description provided for @adminSiteSettingsWebApp.
  ///
  /// In ar, this message translates to:
  /// **'رابط نسخة الويب (لمستخدمي iPhone)'**
  String get adminSiteSettingsWebApp;

  /// No description provided for @adminSiteSettingsUrlError.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرابط كامل يبدأ بـ https://'**
  String get adminSiteSettingsUrlError;

  /// No description provided for @adminSiteSettingsPhoneError.
  ///
  /// In ar, this message translates to:
  /// **'أرقام بس، وممكن يبدأ بـ +'**
  String get adminSiteSettingsPhoneError;

  /// No description provided for @adminSiteSettingsEmailError.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إيميل صحيح'**
  String get adminSiteSettingsEmailError;

  /// No description provided for @adminSiteSettingsSaved.
  ///
  /// In ar, this message translates to:
  /// **'اتحفظت إعدادات الموقع'**
  String get adminSiteSettingsSaved;

  /// No description provided for @storeOpenOnWebsite.
  ///
  /// In ar, this message translates to:
  /// **'افتح المتجر'**
  String get storeOpenOnWebsite;

  /// No description provided for @adminProductNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنتج'**
  String get adminProductNameLabel;

  /// No description provided for @adminProductDescriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get adminProductDescriptionLabel;

  /// No description provided for @adminProductPhotosTitle.
  ///
  /// In ar, this message translates to:
  /// **'صور المنتج'**
  String get adminProductPhotosTitle;

  /// No description provided for @adminProductSomePhotosFailed.
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ المنتج، بس الصور دي ما اترفعتش: {names}. جرب ترفعها تاني من هنا.'**
  String adminProductSomePhotosFailed(String names);

  /// No description provided for @adminColoursTitle.
  ///
  /// In ar, this message translates to:
  /// **'الألوان'**
  String get adminColoursTitle;

  /// No description provided for @adminColoursHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف كل لون المنتج متاح بيه، وارفع صوره تحته. العميل بيشوف صور اللون اللي بيختاره.'**
  String get adminColoursHint;

  /// No description provided for @adminColourAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة لون'**
  String get adminColourAdd;

  /// No description provided for @adminColourOther.
  ///
  /// In ar, this message translates to:
  /// **'لون آخر'**
  String get adminColourOther;

  /// No description provided for @adminColourName.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللون'**
  String get adminColourName;

  /// No description provided for @adminColourTaken.
  ///
  /// In ar, this message translates to:
  /// **'اللون ده مضاف بالفعل'**
  String get adminColourTaken;

  /// No description provided for @adminColourShade.
  ///
  /// In ar, this message translates to:
  /// **'درجة اللون'**
  String get adminColourShade;

  /// No description provided for @adminColourRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف اللون'**
  String get adminColourRemove;

  /// No description provided for @adminGeneralPhotosTitle.
  ///
  /// In ar, this message translates to:
  /// **'صور عامة'**
  String get adminGeneralPhotosTitle;

  /// No description provided for @adminGeneralPhotosHint.
  ///
  /// In ar, this message translates to:
  /// **'صور بتظهر مع كل الألوان (اختياري).'**
  String get adminGeneralPhotosHint;

  /// No description provided for @adminSizesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المقاسات'**
  String get adminSizesTitle;

  /// No description provided for @adminSizesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المقاسات المتاحة. سيبها فاضية لو المنتج مقاس واحد.'**
  String get adminSizesHint;

  /// No description provided for @adminSizesField.
  ///
  /// In ar, this message translates to:
  /// **'مقاس أو أكتر (افصل بفاصلة)'**
  String get adminSizesField;

  /// No description provided for @adminSizesAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get adminSizesAdd;

  /// No description provided for @adminStockTitle.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get adminStockTitle;

  /// No description provided for @adminStockHint.
  ///
  /// In ar, this message translates to:
  /// **'الكمية المتاحة من كل لون وكل مقاس. اللي كميته صفر بيظهر للعميل إنه خلص.'**
  String get adminStockHint;

  /// No description provided for @subscriptionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات'**
  String get subscriptionsTitle;

  /// No description provided for @mySubscriptionTitle.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكي'**
  String get mySubscriptionTitle;

  /// No description provided for @subscriptionStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'ساري'**
  String get subscriptionStatusActive;

  /// No description provided for @subscriptionStatusExpiring.
  ///
  /// In ar, this message translates to:
  /// **'قرّب يخلص'**
  String get subscriptionStatusExpiring;

  /// No description provided for @subscriptionStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهي'**
  String get subscriptionStatusExpired;

  /// No description provided for @subscriptionStatusNone.
  ///
  /// In ar, this message translates to:
  /// **'من غير اشتراك'**
  String get subscriptionStatusNone;

  /// No description provided for @subscriptionsAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get subscriptionsAll;

  /// No description provided for @subscriptionsUnpaidCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مش مدفوع بالكامل'**
  String subscriptionsUnpaidCount(int count);

  /// No description provided for @subscriptionPlanMonthly.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get subscriptionPlanMonthly;

  /// No description provided for @subscriptionPlanQuarterly.
  ///
  /// In ar, this message translates to:
  /// **'3 شهور'**
  String get subscriptionPlanQuarterly;

  /// No description provided for @subscriptionPlanCustom.
  ///
  /// In ar, this message translates to:
  /// **'مدة مخصصة'**
  String get subscriptionPlanCustom;

  /// No description provided for @subscriptionPlanLabel.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get subscriptionPlanLabel;

  /// No description provided for @subscriptionEndsOn.
  ///
  /// In ar, this message translates to:
  /// **'بينتهي {date}'**
  String subscriptionEndsOn(String date);

  /// No description provided for @subscriptionEndedOn.
  ///
  /// In ar, this message translates to:
  /// **'انتهى {date}'**
  String subscriptionEndedOn(String date);

  /// No description provided for @subscriptionPeriod.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String subscriptionPeriod(String start, String end);

  /// No description provided for @subscriptionPaidOf.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع {paid} من {total}'**
  String subscriptionPaidOf(String paid, String total);

  /// No description provided for @subscriptionAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة اشتراك'**
  String get subscriptionAdd;

  /// No description provided for @subscriptionRenew.
  ///
  /// In ar, this message translates to:
  /// **'تجديد'**
  String get subscriptionRenew;

  /// No description provided for @subscriptionEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get subscriptionEdit;

  /// No description provided for @subscriptionDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تحذف الاشتراك ده؟'**
  String get subscriptionDeleteConfirm;

  /// No description provided for @subscriptionStartDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البداية'**
  String get subscriptionStartDate;

  /// No description provided for @subscriptionEndDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النهاية'**
  String get subscriptionEndDate;

  /// No description provided for @subscriptionAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ (ج.م)'**
  String get subscriptionAmount;

  /// No description provided for @subscriptionPaidAmount.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع (ج.م)'**
  String get subscriptionPaidAmount;

  /// No description provided for @subscriptionNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get subscriptionNotes;

  /// No description provided for @subscriptionHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل الاشتراكات'**
  String get subscriptionHistory;

  /// No description provided for @subscriptionHistoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اشتراكات لسه.'**
  String get subscriptionHistoryEmpty;

  /// No description provided for @subscriptionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش لاعبين هنا.'**
  String get subscriptionsEmpty;

  /// No description provided for @subscriptionRemindTitle.
  ///
  /// In ar, this message translates to:
  /// **'فكّر اللاعب بالتجديد'**
  String get subscriptionRemindTitle;

  /// No description provided for @subscriptionRemindWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'تذكير على واتساب'**
  String get subscriptionRemindWhatsApp;

  /// No description provided for @subscriptionRemindInApp.
  ///
  /// In ar, this message translates to:
  /// **'تذكير داخل التطبيق'**
  String get subscriptionRemindInApp;

  /// No description provided for @subscriptionNoPhone.
  ///
  /// In ar, this message translates to:
  /// **'اللاعب ماسجّلش رقم تليفون.'**
  String get subscriptionNoPhone;

  /// No description provided for @subscriptionReminderSent.
  ///
  /// In ar, this message translates to:
  /// **'اتبعت التذكير للاعب.'**
  String get subscriptionReminderSent;

  /// No description provided for @subscriptionReminderAlreadyToday.
  ///
  /// In ar, this message translates to:
  /// **'اتبعت تذكير للاعب ده النهارده.'**
  String get subscriptionReminderAlreadyToday;

  /// No description provided for @subscriptionWhatsAppExpiring.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً {name} 👋 بنفكّرك إن اشتراكك في {club} هينتهي يوم {date}. للتجديد تواصل معانا. شكراً!'**
  String subscriptionWhatsAppExpiring(String name, String club, String date);

  /// No description provided for @subscriptionWhatsAppExpired.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً {name} 👋 بنفكّرك إن اشتراكك في {club} انتهى يوم {date}. للتجديد تواصل معانا. شكراً!'**
  String subscriptionWhatsAppExpired(String name, String club, String date);

  /// No description provided for @subscriptionInvalidDates.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النهاية لازم يكون بعد تاريخ البداية.'**
  String get subscriptionInvalidDates;

  /// No description provided for @subscriptionInvalidPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع مينفعش يكون أكبر من المبلغ.'**
  String get subscriptionInvalidPaid;

  /// No description provided for @mySubscriptionNone.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اشتراك متسجّل ليك لسه.'**
  String get mySubscriptionNone;

  /// No description provided for @mySubscriptionAt.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكك في {club}'**
  String mySubscriptionAt(String club);

  /// No description provided for @notificationSubscriptionExpiringClub.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك {name} هينتهي يوم {date}.'**
  String notificationSubscriptionExpiringClub(String name, String date);

  /// No description provided for @notificationSubscriptionExpiredClub.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك {name} انتهى يوم {date}.'**
  String notificationSubscriptionExpiredClub(String name, String date);

  /// No description provided for @notificationSubscriptionExpiringPlayer.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكك في {club} هينتهي يوم {date}.'**
  String notificationSubscriptionExpiringPlayer(String club, String date);

  /// No description provided for @notificationSubscriptionExpiredPlayer.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكك في {club} انتهى يوم {date}.'**
  String notificationSubscriptionExpiredPlayer(String club, String date);

  /// No description provided for @notificationSubscriptionReminder.
  ///
  /// In ar, this message translates to:
  /// **'{club} بيفكّرك تجدّد اشتراكك.'**
  String notificationSubscriptionReminder(String club);

  /// No description provided for @tournamentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'البطولات'**
  String get tournamentsTitle;

  /// No description provided for @tournamentNew.
  ///
  /// In ar, this message translates to:
  /// **'بطولة جديدة'**
  String get tournamentNew;

  /// No description provided for @tournamentEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البطولة'**
  String get tournamentEdit;

  /// No description provided for @tournamentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش بطولات لسه.'**
  String get tournamentsEmpty;

  /// No description provided for @myTournamentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش بطولات منشورة لناديك لسه.'**
  String get myTournamentsEmpty;

  /// No description provided for @tournamentNoPermission.
  ///
  /// In ar, this message translates to:
  /// **'مش مسموحلك تدير بطولات النادي ده.'**
  String get tournamentNoPermission;

  /// No description provided for @tournamentName.
  ///
  /// In ar, this message translates to:
  /// **'اسم البطولة'**
  String get tournamentName;

  /// No description provided for @tournamentSport.
  ///
  /// In ar, this message translates to:
  /// **'الرياضة'**
  String get tournamentSport;

  /// No description provided for @tournamentNoSport.
  ///
  /// In ar, this message translates to:
  /// **'بدون رياضة'**
  String get tournamentNoSport;

  /// No description provided for @tournamentAgeGroup.
  ///
  /// In ar, this message translates to:
  /// **'الفئة العمرية'**
  String get tournamentAgeGroup;

  /// No description provided for @tournamentStartDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البداية'**
  String get tournamentStartDate;

  /// No description provided for @tournamentEndDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النهاية'**
  String get tournamentEndDate;

  /// No description provided for @tournamentNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get tournamentNotes;

  /// No description provided for @tournamentSectionBasics.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الأساسية'**
  String get tournamentSectionBasics;

  /// No description provided for @tournamentSectionSystem.
  ///
  /// In ar, this message translates to:
  /// **'النظام والقرعة'**
  String get tournamentSectionSystem;

  /// No description provided for @tournamentSectionScoring.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get tournamentSectionScoring;

  /// No description provided for @tournamentSectionLeague.
  ///
  /// In ar, this message translates to:
  /// **'قواعد الدوري'**
  String get tournamentSectionLeague;

  /// No description provided for @tournamentType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المشاركة'**
  String get tournamentType;

  /// No description provided for @tournamentTypeIndividual.
  ///
  /// In ar, this message translates to:
  /// **'فردي'**
  String get tournamentTypeIndividual;

  /// No description provided for @tournamentTypeTeam.
  ///
  /// In ar, this message translates to:
  /// **'فرق'**
  String get tournamentTypeTeam;

  /// No description provided for @tournamentFormat.
  ///
  /// In ar, this message translates to:
  /// **'نظام البطولة'**
  String get tournamentFormat;

  /// No description provided for @tournamentFormatLeague.
  ///
  /// In ar, this message translates to:
  /// **'دوري'**
  String get tournamentFormatLeague;

  /// No description provided for @tournamentFormatKnockout.
  ///
  /// In ar, this message translates to:
  /// **'كأس (خروج مغلوب)'**
  String get tournamentFormatKnockout;

  /// No description provided for @tournamentFormatGroups.
  ///
  /// In ar, this message translates to:
  /// **'مجموعات ثم كأس'**
  String get tournamentFormatGroups;

  /// No description provided for @tournamentDrawMode.
  ///
  /// In ar, this message translates to:
  /// **'القرعة'**
  String get tournamentDrawMode;

  /// No description provided for @tournamentDrawRandom.
  ///
  /// In ar, this message translates to:
  /// **'عشوائية'**
  String get tournamentDrawRandom;

  /// No description provided for @tournamentDrawDirected.
  ///
  /// In ar, this message translates to:
  /// **'موجّهة'**
  String get tournamentDrawDirected;

  /// No description provided for @tournamentScoringGoals.
  ///
  /// In ar, this message translates to:
  /// **'أهداف / نقاط'**
  String get tournamentScoringGoals;

  /// No description provided for @tournamentScoringSets.
  ///
  /// In ar, this message translates to:
  /// **'أشواط'**
  String get tournamentScoringSets;

  /// No description provided for @tournamentBestOf.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأشواط'**
  String get tournamentBestOf;

  /// No description provided for @tournamentBestOfValue.
  ///
  /// In ar, this message translates to:
  /// **'أفضل {count}'**
  String tournamentBestOfValue(int count);

  /// No description provided for @tournamentPointsPerSet.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الشوط'**
  String get tournamentPointsPerSet;

  /// No description provided for @tournamentWinByTwo.
  ///
  /// In ar, this message translates to:
  /// **'الفوز بفارق نقطتين'**
  String get tournamentWinByTwo;

  /// No description provided for @tournamentMaxPoints.
  ///
  /// In ar, this message translates to:
  /// **'حد أقصى للشوط (اختياري)'**
  String get tournamentMaxPoints;

  /// No description provided for @tournamentDoubleRound.
  ///
  /// In ar, this message translates to:
  /// **'ذهاب وعودة'**
  String get tournamentDoubleRound;

  /// No description provided for @tournamentAllowDraws.
  ///
  /// In ar, this message translates to:
  /// **'التعادل مسموح'**
  String get tournamentAllowDraws;

  /// No description provided for @tournamentWinPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الفوز'**
  String get tournamentWinPoints;

  /// No description provided for @tournamentDrawPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط التعادل'**
  String get tournamentDrawPoints;

  /// No description provided for @tournamentLossPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الخسارة'**
  String get tournamentLossPoints;

  /// No description provided for @tournamentGroupsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المجموعات'**
  String get tournamentGroupsCount;

  /// No description provided for @tournamentQualifiers.
  ///
  /// In ar, this message translates to:
  /// **'المتأهلين من كل مجموعة'**
  String get tournamentQualifiers;

  /// No description provided for @tournamentPenalties.
  ///
  /// In ar, this message translates to:
  /// **'ضربات ترجيح عند التعادل في الكأس'**
  String get tournamentPenalties;

  /// No description provided for @tournamentPenaltiesCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الضربات'**
  String get tournamentPenaltiesCount;

  /// No description provided for @tournamentVisibleToPlayers.
  ///
  /// In ar, this message translates to:
  /// **'تظهر للاعبين بعد نشر الجدول'**
  String get tournamentVisibleToPlayers;

  /// No description provided for @tournamentStatusDraft.
  ///
  /// In ar, this message translates to:
  /// **'إعداد'**
  String get tournamentStatusDraft;

  /// No description provided for @tournamentStatusRunning.
  ///
  /// In ar, this message translates to:
  /// **'جارية'**
  String get tournamentStatusRunning;

  /// No description provided for @tournamentStatusFinished.
  ///
  /// In ar, this message translates to:
  /// **'انتهت'**
  String get tournamentStatusFinished;

  /// No description provided for @tournamentParticipantsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مشارك'**
  String tournamentParticipantsCount(int count);

  /// No description provided for @tournamentTabParticipants.
  ///
  /// In ar, this message translates to:
  /// **'المشاركين'**
  String get tournamentTabParticipants;

  /// No description provided for @tournamentTabFixtures.
  ///
  /// In ar, this message translates to:
  /// **'المباريات'**
  String get tournamentTabFixtures;

  /// No description provided for @tournamentTabStandings.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب'**
  String get tournamentTabStandings;

  /// No description provided for @tournamentTabBracket.
  ///
  /// In ar, this message translates to:
  /// **'الكأس'**
  String get tournamentTabBracket;

  /// No description provided for @tournamentAddParticipant.
  ///
  /// In ar, this message translates to:
  /// **'إضافة لاعب'**
  String get tournamentAddParticipant;

  /// No description provided for @tournamentAddTeam.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فريق'**
  String get tournamentAddTeam;

  /// No description provided for @tournamentEditTeam.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفريق'**
  String get tournamentEditTeam;

  /// No description provided for @tournamentTeamName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الفريق'**
  String get tournamentTeamName;

  /// No description provided for @tournamentCaptain.
  ///
  /// In ar, this message translates to:
  /// **'الكابتن'**
  String get tournamentCaptain;

  /// No description provided for @tournamentNoCaptain.
  ///
  /// In ar, this message translates to:
  /// **'بدون كابتن'**
  String get tournamentNoCaptain;

  /// No description provided for @tournamentPickPlayers.
  ///
  /// In ar, this message translates to:
  /// **'اختار اللاعبين'**
  String get tournamentPickPlayers;

  /// No description provided for @tournamentPlayerTaken.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل في مشارك تاني'**
  String get tournamentPlayerTaken;

  /// No description provided for @tournamentDirectedHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب المشاركين لترتيبهم — الأول هو المصنف رقم 1.'**
  String get tournamentDirectedHint;

  /// No description provided for @tournamentGenerate.
  ///
  /// In ar, this message translates to:
  /// **'توليد الجدول ونشره'**
  String get tournamentGenerate;

  /// No description provided for @tournamentResetSchedule.
  ///
  /// In ar, this message translates to:
  /// **'حذف الجدول'**
  String get tournamentResetSchedule;

  /// No description provided for @tournamentResetConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تحذف الجدول وترجع لمرحلة الإعداد؟'**
  String get tournamentResetConfirm;

  /// No description provided for @tournamentDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تحذف البطولة دي بكل مبارياتها؟'**
  String get tournamentDeleteConfirm;

  /// No description provided for @tournamentNeedTwo.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مشاركين اتنين على الأقل.'**
  String get tournamentNeedTwo;

  /// No description provided for @tournamentRound.
  ///
  /// In ar, this message translates to:
  /// **'الجولة {round}'**
  String tournamentRound(int round);

  /// No description provided for @tournamentGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة {name}'**
  String tournamentGroup(String name);

  /// No description provided for @tournamentFinal.
  ///
  /// In ar, this message translates to:
  /// **'النهائي'**
  String get tournamentFinal;

  /// No description provided for @tournamentSemiFinal.
  ///
  /// In ar, this message translates to:
  /// **'نصف النهائي'**
  String get tournamentSemiFinal;

  /// No description provided for @tournamentQuarterFinal.
  ///
  /// In ar, this message translates to:
  /// **'ربع النهائي'**
  String get tournamentQuarterFinal;

  /// No description provided for @tournamentRoundOf.
  ///
  /// In ar, this message translates to:
  /// **'دور الـ {count}'**
  String tournamentRoundOf(int count);

  /// No description provided for @tournamentBye.
  ///
  /// In ar, this message translates to:
  /// **'صعود مباشر'**
  String get tournamentBye;

  /// No description provided for @tournamentTbd.
  ///
  /// In ar, this message translates to:
  /// **'لم يتحدد'**
  String get tournamentTbd;

  /// No description provided for @tournamentRecordResult.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل النتيجة'**
  String get tournamentRecordResult;

  /// No description provided for @tournamentClearResult.
  ///
  /// In ar, this message translates to:
  /// **'مسح النتيجة'**
  String get tournamentClearResult;

  /// No description provided for @tournamentSwapSides.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الطرفين'**
  String get tournamentSwapSides;

  /// No description provided for @tournamentPenaltiesShort.
  ///
  /// In ar, this message translates to:
  /// **'ترجيح'**
  String get tournamentPenaltiesShort;

  /// No description provided for @tournamentSet.
  ///
  /// In ar, this message translates to:
  /// **'الشوط {number}'**
  String tournamentSet(int number);

  /// No description provided for @tournamentAddSet.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شوط'**
  String get tournamentAddSet;

  /// No description provided for @tournamentMatchDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get tournamentMatchDate;

  /// No description provided for @tournamentMatchTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get tournamentMatchTime;

  /// No description provided for @tournamentMatchLocation.
  ///
  /// In ar, this message translates to:
  /// **'المكان'**
  String get tournamentMatchLocation;

  /// No description provided for @tournamentNoSchedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول لسه متولّدش.'**
  String get tournamentNoSchedule;

  /// No description provided for @tournamentPlayed.
  ///
  /// In ar, this message translates to:
  /// **'لعب'**
  String get tournamentPlayed;

  /// No description provided for @tournamentWon.
  ///
  /// In ar, this message translates to:
  /// **'فاز'**
  String get tournamentWon;

  /// No description provided for @tournamentDrawn.
  ///
  /// In ar, this message translates to:
  /// **'تعادل'**
  String get tournamentDrawn;

  /// No description provided for @tournamentLost.
  ///
  /// In ar, this message translates to:
  /// **'خسر'**
  String get tournamentLost;

  /// No description provided for @tournamentGoalDiff.
  ///
  /// In ar, this message translates to:
  /// **'فارق'**
  String get tournamentGoalDiff;

  /// No description provided for @tournamentPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط'**
  String get tournamentPoints;

  /// No description provided for @tournamentYouPlay.
  ///
  /// In ar, this message translates to:
  /// **'أنت مشارك'**
  String get tournamentYouPlay;

  /// No description provided for @tournamentYourTeam.
  ///
  /// In ar, this message translates to:
  /// **'فريقك'**
  String get tournamentYourTeam;

  /// No description provided for @coachPermManageTournaments.
  ///
  /// In ar, this message translates to:
  /// **'إدارة البطولات'**
  String get coachPermManageTournaments;

  /// No description provided for @notificationTournamentScheduled.
  ///
  /// In ar, this message translates to:
  /// **'{club} نشر جدول {tournament}.'**
  String notificationTournamentScheduled(String club, String tournament);

  /// No description provided for @notificationTournamentResult.
  ///
  /// In ar, this message translates to:
  /// **'اتسجّلت نتيجة مباراتك في {tournament}.'**
  String notificationTournamentResult(String tournament);

  /// No description provided for @tournamentProgress.
  ///
  /// In ar, this message translates to:
  /// **'تقدّم البطولة'**
  String get tournamentProgress;

  /// No description provided for @tournamentMatchesPlayed.
  ///
  /// In ar, this message translates to:
  /// **'{played} من {total} مباراة'**
  String tournamentMatchesPlayed(int played, int total);

  /// No description provided for @tournamentNextMatch.
  ///
  /// In ar, this message translates to:
  /// **'المباراة الجاية'**
  String get tournamentNextMatch;

  /// No description provided for @tournamentYourNextMatch.
  ///
  /// In ar, this message translates to:
  /// **'مباراتك الجاية'**
  String get tournamentYourNextMatch;

  /// No description provided for @tournamentFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get tournamentFilterAll;

  /// No description provided for @tournamentFilterUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get tournamentFilterUpcoming;

  /// No description provided for @tournamentFilterFinished.
  ///
  /// In ar, this message translates to:
  /// **'المنتهية'**
  String get tournamentFilterFinished;

  /// No description provided for @tournamentFilterMine.
  ///
  /// In ar, this message translates to:
  /// **'مبارياتي'**
  String get tournamentFilterMine;

  /// No description provided for @tournamentMatchUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادمة'**
  String get tournamentMatchUpcoming;

  /// No description provided for @tournamentMatchPlayed.
  ///
  /// In ar, this message translates to:
  /// **'انتهت'**
  String get tournamentMatchPlayed;

  /// No description provided for @tournamentNoMatchesHere.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مباريات هنا.'**
  String get tournamentNoMatchesHere;

  /// No description provided for @tournamentQualifies.
  ///
  /// In ar, this message translates to:
  /// **'يتأهل للأدوار الإقصائية'**
  String get tournamentQualifies;

  /// No description provided for @tournamentTieBreakNote.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب حسب النقاط، ثم الفارق، ثم المسجّل، ثم المواجهة المباشرة.'**
  String get tournamentTieBreakNote;

  /// No description provided for @tournamentScoredFor.
  ///
  /// In ar, this message translates to:
  /// **'له'**
  String get tournamentScoredFor;

  /// No description provided for @tournamentScoredAgainst.
  ///
  /// In ar, this message translates to:
  /// **'عليه'**
  String get tournamentScoredAgainst;

  /// No description provided for @tournamentFormWin.
  ///
  /// In ar, this message translates to:
  /// **'ف'**
  String get tournamentFormWin;

  /// No description provided for @tournamentFormDraw.
  ///
  /// In ar, this message translates to:
  /// **'ت'**
  String get tournamentFormDraw;

  /// No description provided for @tournamentFormLoss.
  ///
  /// In ar, this message translates to:
  /// **'خ'**
  String get tournamentFormLoss;

  /// No description provided for @tournamentChampion.
  ///
  /// In ar, this message translates to:
  /// **'البطل'**
  String get tournamentChampion;

  /// No description provided for @tournamentChampionTbd.
  ///
  /// In ar, this message translates to:
  /// **'يتحدد في النهائي'**
  String get tournamentChampionTbd;

  /// No description provided for @tournamentPathOf.
  ///
  /// In ar, this message translates to:
  /// **'طريق {name}'**
  String tournamentPathOf(String name);

  /// No description provided for @tournamentNotPlayedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُلعب بعد'**
  String get tournamentNotPlayedYet;

  /// No description provided for @tournamentPanHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب وكبّر بإصبعين، واضغط على فريق لتلوين طريقه'**
  String get tournamentPanHint;

  /// No description provided for @tournamentTeamColumn.
  ///
  /// In ar, this message translates to:
  /// **'الفريق'**
  String get tournamentTeamColumn;

  /// No description provided for @groupsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المجموعات'**
  String get groupsTitle;

  /// No description provided for @groupNew.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة جديدة'**
  String get groupNew;

  /// No description provided for @groupEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المجموعة'**
  String get groupEdit;

  /// No description provided for @groupDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف المجموعة'**
  String get groupDelete;

  /// No description provided for @groupDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هتتحذف المجموعة ومواعيدها الجاية من التقويم. الحضور اللي اتسجل قبل كده هيفضل في سجل اللاعيبة.'**
  String get groupDeleteConfirm;

  /// No description provided for @groupsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش مجموعات. اعمل أول مجموعة، ومواعيدها هتنزل في التقويم لوحدها.'**
  String get groupsEmpty;

  /// No description provided for @groupsEmptyForCoach.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش مجموعات بتدربها في النادي ده.'**
  String get groupsEmptyForCoach;

  /// No description provided for @groupTodayTraining.
  ///
  /// In ar, this message translates to:
  /// **'تدريب النهارده، {time}'**
  String groupTodayTraining(String time);

  /// No description provided for @groupAttendanceMissing.
  ///
  /// In ar, this message translates to:
  /// **'{group}: الحضور لسه ماتسجلش'**
  String groupAttendanceMissing(String group);

  /// No description provided for @groupPlayersCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش لاعيبة} =1{لاعب واحد} =2{لاعبين} few{{count} لاعيبة} other{{count} لاعب}}'**
  String groupPlayersCount(int count);

  /// No description provided for @groupMonthRate.
  ///
  /// In ar, this message translates to:
  /// **'حضور الشهر {rate}%'**
  String groupMonthRate(int rate);

  /// No description provided for @groupUnnamedCoach.
  ///
  /// In ar, this message translates to:
  /// **'مدرب بدون اسم'**
  String get groupUnnamedCoach;

  /// No description provided for @groupTabPlayers.
  ///
  /// In ar, this message translates to:
  /// **'اللاعيبة'**
  String get groupTabPlayers;

  /// No description provided for @groupTabAttendance.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get groupTabAttendance;

  /// No description provided for @groupBornIn.
  ///
  /// In ar, this message translates to:
  /// **'مواليد {year}'**
  String groupBornIn(String year);

  /// No description provided for @groupNoPlayers.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش لاعيبة في المجموعة دي.'**
  String get groupNoPlayers;

  /// No description provided for @groupLatestSessions.
  ///
  /// In ar, this message translates to:
  /// **'آخر التدريبات'**
  String get groupLatestSessions;

  /// No description provided for @groupWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get groupWhatsApp;

  /// No description provided for @groupName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المجموعة'**
  String get groupName;

  /// No description provided for @groupNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: تحت 12 سنة'**
  String get groupNameHint;

  /// No description provided for @groupLocation.
  ///
  /// In ar, this message translates to:
  /// **'مكان التدريب'**
  String get groupLocation;

  /// No description provided for @groupTimes.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد الثابتة كل أسبوع'**
  String get groupTimes;

  /// No description provided for @groupAddTime.
  ///
  /// In ar, this message translates to:
  /// **'ضيف ميعاد'**
  String get groupAddTime;

  /// No description provided for @groupFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {time}'**
  String groupFrom(String time);

  /// No description provided for @groupTo.
  ///
  /// In ar, this message translates to:
  /// **'لـ {time}'**
  String groupTo(String time);

  /// No description provided for @groupTimeOrder.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد نهاية التدريب لازم يكون بعد بدايته.'**
  String get groupTimeOrder;

  /// No description provided for @groupFieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'الخانة دي مطلوبة'**
  String get groupFieldRequired;

  /// No description provided for @groupCoaches.
  ///
  /// In ar, this message translates to:
  /// **'المدربين'**
  String get groupCoaches;

  /// No description provided for @groupNoCoaches.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مدربين في النادي لسه. ممكن تضيفهم بعدين.'**
  String get groupNoCoaches;

  /// No description provided for @groupPickPlayers.
  ///
  /// In ar, this message translates to:
  /// **'اختار اللاعيبة'**
  String get groupPickPlayers;

  /// No description provided for @groupPickDone.
  ///
  /// In ar, this message translates to:
  /// **'تم ({count})'**
  String groupPickDone(int count);

  /// No description provided for @groupSearchPlayer.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم اللاعب'**
  String get groupSearchPlayer;

  /// No description provided for @groupSelectAll.
  ///
  /// In ar, this message translates to:
  /// **'اختار الكل ({count})'**
  String groupSelectAll(int count);

  /// No description provided for @groupClubHasNoPlayers.
  ///
  /// In ar, this message translates to:
  /// **'مفيش لاعيبة في النادي لسه.'**
  String get groupClubHasNoPlayers;

  /// No description provided for @attendancePresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendancePresent;

  /// No description provided for @attendanceLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get attendanceLate;

  /// No description provided for @attendanceExcused.
  ///
  /// In ar, this message translates to:
  /// **'بعذر'**
  String get attendanceExcused;

  /// No description provided for @attendanceAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غايب'**
  String get attendanceAbsent;

  /// No description provided for @attendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get attendanceTitle;

  /// No description provided for @attendanceTake.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الحضور'**
  String get attendanceTake;

  /// No description provided for @attendanceSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الحضور'**
  String get attendanceSave;

  /// No description provided for @attendanceSaved.
  ///
  /// In ar, this message translates to:
  /// **'الحضور اتحفظ'**
  String get attendanceSaved;

  /// No description provided for @attendanceAllPresent.
  ///
  /// In ar, this message translates to:
  /// **'الكل حاضر'**
  String get attendanceAllPresent;

  /// No description provided for @attendanceRestPresent.
  ///
  /// In ar, this message translates to:
  /// **'الباقي حاضر'**
  String get attendanceRestPresent;

  /// No description provided for @attendanceCount.
  ///
  /// In ar, this message translates to:
  /// **'حاضر {attended} من {total}، فاضل {left}'**
  String attendanceCount(int attended, int total, int left);

  /// No description provided for @attendanceTooEarly.
  ///
  /// In ar, this message translates to:
  /// **'الحضور بيتسجل يوم التدريب أو بعده.'**
  String get attendanceTooEarly;

  /// No description provided for @attendanceRecorded.
  ///
  /// In ar, this message translates to:
  /// **'الحضور اتسجل'**
  String get attendanceRecorded;

  /// No description provided for @attendanceNotRecorded.
  ///
  /// In ar, this message translates to:
  /// **'الحضور لسه ماتسجلش'**
  String get attendanceNotRecorded;

  /// No description provided for @attendanceNoneThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حضور متسجل في الشهر ده.'**
  String get attendanceNoneThisMonth;

  /// No description provided for @attendanceStatRate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الحضور'**
  String get attendanceStatRate;

  /// No description provided for @attendanceStatSessions.
  ///
  /// In ar, this message translates to:
  /// **'تدريب اتسجل'**
  String get attendanceStatSessions;

  /// No description provided for @attendanceStatFollowUp.
  ///
  /// In ar, this message translates to:
  /// **'محتاج متابعة'**
  String get attendanceStatFollowUp;

  /// No description provided for @attendanceFollowUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'غابوا 3 مرات أو أكتر ورا بعض'**
  String get attendanceFollowUpTitle;

  /// No description provided for @attendanceStreak.
  ///
  /// In ar, this message translates to:
  /// **'غاب {count} مرات ورا بعض'**
  String attendanceStreak(int count);

  /// No description provided for @attendanceWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا {name}، لاحظنا غيابك عن تدريبات {group} الأخيرة. طمّنا عليك، وهترجع إمتى؟'**
  String attendanceWhatsApp(String name, String group);

  /// No description provided for @attendancePerPlayer.
  ///
  /// In ar, this message translates to:
  /// **'نسبة كل لاعب'**
  String get attendancePerPlayer;

  /// No description provided for @myAttendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'حضوري'**
  String get myAttendanceTitle;

  /// No description provided for @myAttendanceCount.
  ///
  /// In ar, this message translates to:
  /// **'حضرت {attended} من {total} تدريب'**
  String myAttendanceCount(int attended, int total);

  /// No description provided for @myAttendanceNext.
  ///
  /// In ar, this message translates to:
  /// **'التدريب الجاي'**
  String get myAttendanceNext;

  /// No description provided for @myAttendanceLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل الشهر'**
  String get myAttendanceLog;

  /// No description provided for @myAttendanceNoGroup.
  ///
  /// In ar, this message translates to:
  /// **'لسه مش مضاف لأي مجموعة تدريب.'**
  String get myAttendanceNoGroup;

  /// No description provided for @monthPrevious.
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get monthPrevious;

  /// No description provided for @monthNext.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الجاي'**
  String get monthNext;

  /// No description provided for @coachPermManageGroups.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المجموعات والحضور'**
  String get coachPermManageGroups;

  /// No description provided for @notificationAttendanceAbsent.
  ///
  /// In ar, this message translates to:
  /// **'اتسجّلت غايب عن تدريب {group}.'**
  String notificationAttendanceAbsent(String group);

  /// No description provided for @notificationAttendanceStreak.
  ///
  /// In ar, this message translates to:
  /// **'{name} غاب 3 مرات ورا بعض عن تدريب {group}.'**
  String notificationAttendanceStreak(String name, String group);

  /// No description provided for @paymentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحصيل'**
  String get paymentsTitle;

  /// No description provided for @paymentsPlayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفعات اللاعب'**
  String get paymentsPlayerTitle;

  /// No description provided for @paymentsAndReceipts.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات والإيصالات'**
  String get paymentsAndReceipts;

  /// No description provided for @paymentsCollected.
  ///
  /// In ar, this message translates to:
  /// **'اتحصّل الشهر ده'**
  String get paymentsCollected;

  /// No description provided for @paymentsRemaining.
  ///
  /// In ar, this message translates to:
  /// **'لسه باقي'**
  String get paymentsRemaining;

  /// No description provided for @paymentsOwing.
  ///
  /// In ar, this message translates to:
  /// **'عليهم فلوس ({count})'**
  String paymentsOwing(int count);

  /// No description provided for @paymentsLargestFirst.
  ///
  /// In ar, this message translates to:
  /// **'الأكبر الأول'**
  String get paymentsLargestFirst;

  /// No description provided for @paymentsNoneOwing.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حد عليه فلوس.'**
  String get paymentsNoneOwing;

  /// No description provided for @paymentsOwes.
  ///
  /// In ar, this message translates to:
  /// **'باقي عليه'**
  String get paymentsOwes;

  /// No description provided for @paymentRecord.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دفعة'**
  String get paymentRecord;

  /// No description provided for @paymentRemind.
  ///
  /// In ar, this message translates to:
  /// **'فكّره'**
  String get paymentRemind;

  /// No description provided for @paymentRemindMessage.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً {name} 👋 بنفكّرك إن باقي عليك {amount} من اشتراكك في {club}. شكراً!'**
  String paymentRemindMessage(String name, String amount, String club);

  /// No description provided for @moneyEgp.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م'**
  String moneyEgp(String amount);

  /// No description provided for @paymentMethodCash.
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodInstapay.
  ///
  /// In ar, this message translates to:
  /// **'إنستاباي'**
  String get paymentMethodInstapay;

  /// No description provided for @paymentMethodVodafone.
  ///
  /// In ar, this message translates to:
  /// **'فودافون كاش'**
  String get paymentMethodVodafone;

  /// No description provided for @paymentMethodBank.
  ///
  /// In ar, this message translates to:
  /// **'تحويل بنكي'**
  String get paymentMethodBank;

  /// No description provided for @paymentsTotal.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك'**
  String get paymentsTotal;

  /// No description provided for @paymentsPaid.
  ///
  /// In ar, this message translates to:
  /// **'اتدفع'**
  String get paymentsPaid;

  /// No description provided for @paymentsLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي'**
  String get paymentsLeft;

  /// No description provided for @paymentsList.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات'**
  String get paymentsList;

  /// No description provided for @paymentsListEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش دفعات لسه.'**
  String get paymentsListEmpty;

  /// No description provided for @paymentsNoSubscription.
  ///
  /// In ar, this message translates to:
  /// **'اللاعب ده معندوش اشتراك لسه. النادي يضيفه من صفحة الاشتراكات.'**
  String get paymentsNoSubscription;

  /// No description provided for @paymentsCancelledNote.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة الملغية بتفضل ظاهرة في السجل، ومابتتحسبش في المدفوع.'**
  String get paymentsCancelledNote;

  /// No description provided for @paymentReceivedBy.
  ///
  /// In ar, this message translates to:
  /// **'استلمها {name}'**
  String paymentReceivedBy(String name);

  /// No description provided for @paymentReceiptNo.
  ///
  /// In ar, this message translates to:
  /// **'إيصال {number}'**
  String paymentReceiptNo(int number);

  /// No description provided for @paymentOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد سابق'**
  String get paymentOpening;

  /// No description provided for @paymentOpeningHint.
  ///
  /// In ar, this message translates to:
  /// **'من قبل ما سجل الدفعات يبدأ'**
  String get paymentOpeningHint;

  /// No description provided for @paymentCancelledBecause.
  ///
  /// In ar, this message translates to:
  /// **'اتلغت: {reason}'**
  String paymentCancelledBecause(String reason);

  /// No description provided for @paymentReasonDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت مرتين بالغلط'**
  String get paymentReasonDuplicate;

  /// No description provided for @paymentReasonAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ مكتوب غلط'**
  String get paymentReasonAmount;

  /// No description provided for @paymentReasonRefunded.
  ///
  /// In ar, this message translates to:
  /// **'الفلوس رجعت للاعب'**
  String get paymentReasonRefunded;

  /// No description provided for @paymentReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب تاني'**
  String get paymentReasonOther;

  /// No description provided for @paymentFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get paymentFormTitle;

  /// No description provided for @paymentFormOwes.
  ///
  /// In ar, this message translates to:
  /// **'{name}، باقي عليه {amount}'**
  String paymentFormOwes(String name, String amount);

  /// No description provided for @paymentAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ (ج.م)'**
  String get paymentAmount;

  /// No description provided for @paymentAllLeft.
  ///
  /// In ar, this message translates to:
  /// **'كل الباقي'**
  String get paymentAllLeft;

  /// No description provided for @paymentHalfLeft.
  ///
  /// In ar, this message translates to:
  /// **'نص الباقي'**
  String get paymentHalfLeft;

  /// No description provided for @paymentHintEmpty.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ'**
  String get paymentHintEmpty;

  /// No description provided for @paymentHintTooMuch.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من الباقي عليه ({amount})'**
  String paymentHintTooMuch(String amount);

  /// No description provided for @paymentHintSettles.
  ///
  /// In ar, this message translates to:
  /// **'كده الاشتراك اتدفع بالكامل'**
  String get paymentHintSettles;

  /// No description provided for @paymentHintLeaves.
  ///
  /// In ar, this message translates to:
  /// **'هيفضل عليه {amount}'**
  String paymentHintLeaves(String amount);

  /// No description provided for @paymentMethodLabel.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get paymentMethodLabel;

  /// No description provided for @paymentDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفع'**
  String get paymentDate;

  /// No description provided for @paymentDateToday.
  ///
  /// In ar, this message translates to:
  /// **'{date} (النهارده)'**
  String paymentDateToday(String date);

  /// No description provided for @paymentNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get paymentNote;

  /// No description provided for @paymentNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: رقم التحويل'**
  String get paymentNoteHint;

  /// No description provided for @paymentRecordingAs.
  ///
  /// In ar, this message translates to:
  /// **'هتتسجل باسمك: {name}'**
  String paymentRecordingAs(String name);

  /// No description provided for @paymentSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ واعمل الإيصال'**
  String get paymentSave;

  /// No description provided for @paymentCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدفعة'**
  String get paymentCancel;

  /// No description provided for @paymentCancelReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get paymentCancelReason;

  /// No description provided for @paymentAfterCancel.
  ///
  /// In ar, this message translates to:
  /// **'بعد الإلغاء'**
  String get paymentAfterCancel;

  /// No description provided for @paymentCancelNote.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة مش هتتمسح. هتفضل في السجل عليها السبب، وإيصال {number} هيتكتب عليه \"ملغي\".'**
  String paymentCancelNote(int number);

  /// No description provided for @paymentBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get paymentBack;

  /// No description provided for @receiptTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيصال دفع'**
  String get receiptTitle;

  /// No description provided for @receiptNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم'**
  String get receiptNumber;

  /// No description provided for @receiptReceived.
  ///
  /// In ar, this message translates to:
  /// **'استلمنا مبلغ'**
  String get receiptReceived;

  /// No description provided for @receiptFrom.
  ///
  /// In ar, this message translates to:
  /// **'من اللاعب'**
  String get receiptFrom;

  /// No description provided for @receiptFor.
  ///
  /// In ar, this message translates to:
  /// **'مقابل'**
  String get receiptFor;

  /// No description provided for @receiptForPlan.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك ({plan})'**
  String receiptForPlan(String plan);

  /// No description provided for @receiptPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get receiptPeriod;

  /// No description provided for @receiptDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get receiptDate;

  /// No description provided for @receiptReceiver.
  ///
  /// In ar, this message translates to:
  /// **'استلمها'**
  String get receiptReceiver;

  /// No description provided for @receiptTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الاشتراك'**
  String get receiptTotal;

  /// No description provided for @receiptPaidSoFar.
  ///
  /// In ar, this message translates to:
  /// **'اتدفع لحد دلوقتي'**
  String get receiptPaidSoFar;

  /// No description provided for @receiptCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get receiptCancelled;

  /// No description provided for @receiptWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'ابعته على واتساب'**
  String get receiptWhatsApp;

  /// No description provided for @receiptPdfDownload.
  ///
  /// In ar, this message translates to:
  /// **'نزّله PDF'**
  String get receiptPdfDownload;

  /// No description provided for @receiptPdfShare.
  ///
  /// In ar, this message translates to:
  /// **'ابعته أو احفظه PDF'**
  String get receiptPdfShare;

  /// No description provided for @receiptPdfFailed.
  ///
  /// In ar, this message translates to:
  /// **'ماقدرناش نجهّز الـ PDF. جرّب تاني.'**
  String get receiptPdfFailed;

  /// No description provided for @receiptWhatsAppMessage.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً {name} 👋 استلمنا منك {amount} ({method}) يوم {date}. إيصال رقم {number}، والباقي على اشتراكك {left}. شكراً، {club}'**
  String receiptWhatsAppMessage(
    String name,
    String amount,
    String method,
    String date,
    int number,
    String left,
    String club,
  );

  /// No description provided for @paymentsMine.
  ///
  /// In ar, this message translates to:
  /// **'دفعاتي'**
  String get paymentsMine;

  /// No description provided for @paymentsMinePaid.
  ///
  /// In ar, this message translates to:
  /// **'دفعت {paid} من {total}'**
  String paymentsMinePaid(String paid, String total);

  /// No description provided for @coachPermRecordPayments.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدفعات'**
  String get coachPermRecordPayments;

  /// No description provided for @treasuryTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخزنة'**
  String get treasuryTitle;

  /// No description provided for @treasuryAllMonths.
  ///
  /// In ar, this message translates to:
  /// **'كل الشهور'**
  String get treasuryAllMonths;

  /// No description provided for @treasuryNet.
  ///
  /// In ar, this message translates to:
  /// **'صافي الشهر'**
  String get treasuryNet;

  /// No description provided for @treasuryYearNet.
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get treasuryYearNet;

  /// No description provided for @treasuryIncomeTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإيرادات'**
  String get treasuryIncomeTotal;

  /// No description provided for @treasuryExpenseTotal.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات'**
  String get treasuryExpenseTotal;

  /// No description provided for @treasurySpentOn.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات راحت فين'**
  String get treasurySpentOn;

  /// No description provided for @treasuryEntries.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get treasuryEntries;

  /// No description provided for @treasuryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات في الشهر ده لسه.'**
  String get treasuryEmpty;

  /// No description provided for @treasuryYearEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات في السنة دي.'**
  String get treasuryYearEmpty;

  /// No description provided for @treasurySubscriptions.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكات اللاعيبة'**
  String get treasurySubscriptions;

  /// No description provided for @treasurySubscriptionsHint.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دفعة واحدة، بتتسجل لوحدها} =2{دفعتين، بيتسجلوا لوحدهم} few{{count} دفعات، بتتسجل لوحدها} other{{count} دفعة، بتتسجل لوحدها}}'**
  String treasurySubscriptionsHint(int count);

  /// No description provided for @treasuryInOut.
  ///
  /// In ar, this message translates to:
  /// **'دخل {income}، خرج {expense}'**
  String treasuryInOut(String income, String expense);

  /// No description provided for @treasuryRecord.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مصروف أو إيراد'**
  String get treasuryRecord;

  /// No description provided for @treasuryNewEntry.
  ///
  /// In ar, this message translates to:
  /// **'حركة جديدة'**
  String get treasuryNewEntry;

  /// No description provided for @treasuryExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get treasuryExpense;

  /// No description provided for @treasuryIncome.
  ///
  /// In ar, this message translates to:
  /// **'إيراد'**
  String get treasuryIncome;

  /// No description provided for @treasuryCategory.
  ///
  /// In ar, this message translates to:
  /// **'البند'**
  String get treasuryCategory;

  /// No description provided for @treasuryMethod.
  ///
  /// In ar, this message translates to:
  /// **'الطريقة'**
  String get treasuryMethod;

  /// No description provided for @treasuryNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get treasuryNote;

  /// No description provided for @treasuryNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: ملعب شهر ديسمبر'**
  String get treasuryNoteHint;

  /// No description provided for @treasurySaveExpense.
  ///
  /// In ar, this message translates to:
  /// **'احفظ المصروف'**
  String get treasurySaveExpense;

  /// No description provided for @treasurySaveIncome.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الإيراد'**
  String get treasurySaveIncome;

  /// No description provided for @treasuryWrongTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحركة دي غلط؟'**
  String get treasuryWrongTitle;

  /// No description provided for @treasuryWrongBody.
  ///
  /// In ar, this message translates to:
  /// **'الغيها واكتب السبب، وسجّلها من جديد. هتفضل ظاهرة في السجل ومش هتتحسب في الصافي.'**
  String get treasuryWrongBody;

  /// No description provided for @treasuryCancelHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: المبلغ مكتوب غلط'**
  String get treasuryCancelHint;

  /// No description provided for @treasuryCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحركة'**
  String get treasuryCancel;

  /// No description provided for @treasuryYearPrevious.
  ///
  /// In ar, this message translates to:
  /// **'السنة اللي فاتت'**
  String get treasuryYearPrevious;

  /// No description provided for @treasuryYearNext.
  ///
  /// In ar, this message translates to:
  /// **'السنة الجاية'**
  String get treasuryYearNext;

  /// No description provided for @treasuryCatRent.
  ///
  /// In ar, this message translates to:
  /// **'إيجار ملعب'**
  String get treasuryCatRent;

  /// No description provided for @treasuryCatSalaries.
  ///
  /// In ar, this message translates to:
  /// **'مرتبات'**
  String get treasuryCatSalaries;

  /// No description provided for @treasuryCatKit.
  ///
  /// In ar, this message translates to:
  /// **'ملابس ومعدات'**
  String get treasuryCatKit;

  /// No description provided for @treasuryCatReferees.
  ///
  /// In ar, this message translates to:
  /// **'حكام'**
  String get treasuryCatReferees;

  /// No description provided for @treasuryCatTransport.
  ///
  /// In ar, this message translates to:
  /// **'انتقالات'**
  String get treasuryCatTransport;

  /// No description provided for @treasuryCatSponsorship.
  ///
  /// In ar, this message translates to:
  /// **'رعاية'**
  String get treasuryCatSponsorship;

  /// No description provided for @treasuryCatKitSales.
  ///
  /// In ar, this message translates to:
  /// **'بيع ملابس'**
  String get treasuryCatKitSales;

  /// No description provided for @treasuryCatDonations.
  ///
  /// In ar, this message translates to:
  /// **'تبرعات'**
  String get treasuryCatDonations;

  /// No description provided for @treasuryCatOther.
  ///
  /// In ar, this message translates to:
  /// **'حاجة تانية'**
  String get treasuryCatOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
