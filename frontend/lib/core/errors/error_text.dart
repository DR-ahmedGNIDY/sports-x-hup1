/// Arabic text for every error the server (or the network layer) can send.
///
/// The server answers in English — it is the stable, greppable form, and the
/// same API serves logs and tools. The app, though, is Arabic-first, and a
/// raw English sentence in the middle of an Arabic screen reads as a crash.
/// So the translation happens here, once, at the single point every failed
/// request passes through ([AppException.message]), instead of in every
/// screen.
///
/// When a message is not in the table (a new backend message, or a
/// class-validator default such as "email must be an email"), Arabic users
/// get a sentence chosen by the HTTP status — never the English text.
/// Adding a backend message? Add its Arabic here too.
library;

/// Kept in step with the app language by LocaleController. English until
/// then, which is also what keeps tests comparing the server's own text.
String errorLanguageCode = 'en';

String localizeError(String raw, int? statusCode) {
  if (errorLanguageCode != 'ar') return raw;
  final text = raw.trim();

  final exact = _exact[text];
  if (exact != null) return exact;

  for (final (pattern, build) in _patterns) {
    final match = pattern.firstMatch(text);
    if (match != null) return build(match);
  }

  // class-validator sends several messages joined by ", ": translate each
  // part when every part is known.
  if (text.contains(', ')) {
    final parts = text.split(', ').map((p) => _exact[p.trim()]).toList();
    if (parts.every((p) => p != null)) return parts.join('، ');
  }

  return _byStatus(statusCode);
}

String _byStatus(int? statusCode) => switch (statusCode) {
  400 || 422 => 'البيانات المدخلة مش صحيحة. راجعها وجرّب تاني.',
  401 => 'انتهت جلستك. سجّل الدخول تاني.',
  403 => 'معندكش صلاحية تعمل ده.',
  404 => 'العنصر ده مش موجود أو اتمسح.',
  409 => 'العنصر ده موجود بالفعل.',
  413 => 'الملف كبير جدًا.',
  429 => 'محاولات كتير ورا بعض. استنى شوية وجرّب تاني.',
  _ => 'حصلت مشكلة. جرّب تاني بعد شوية.',
};

final List<(RegExp, String Function(RegExpMatch))> _patterns = [
  (
    RegExp(
      r'^(?:A |An )?(?:PHOTO|VIDEO|photo|video|post image|store image|club logo)? ?(?:upload )?must be one of: (.+)\.$',
    ),
    (m) => 'نوع الملف مش مدعوم. الأنواع المسموحة: ${m[1]}.',
  ),
  (
    RegExp(r'^Unsupported file type "(.*)"\. Allowed: (.+)\.$'),
    (m) => 'نوع الملف مش مدعوم. الأنواع المسموحة: ${m[2]}.',
  ),
  (
    RegExp(r'^Photo exceeds the (.+)MB limit\.$'),
    (m) => 'الصورة أكبر من الحد المسموح (${m[1]} ميجا).',
  ),
  (
    RegExp(r'^Video exceeds the (.+)MB limit\.$'),
    (m) => 'الفيديو أكبر من الحد المسموح (${m[1]} ميجا).',
  ),
  (
    RegExp(r'^A product can hold at most (\d+) images\.$'),
    (m) => 'المنتج ياخد ${m[1]} صور بحد أقصى.',
  ),
  (
    RegExp(r'^A player is already entered in "(.*)"\.$'),
    (m) => 'فيه لاعب مسجّل بالفعل في "${m[1]}".',
  ),
  (
    RegExp(r'^An order cannot move from (\w+) to (\w+)\.$'),
    (m) => 'مينفعش تغيّر حالة الطلب من ${m[1]} إلى ${m[2]}.',
  ),
  (
    RegExp(r'^Qualifiers per group must be fewer than (\d+)\.$'),
    (m) => 'عدد المتأهلين من كل مجموعة لازم يكون أقل من ${m[1]}.',
  ),
  (
    RegExp(r'^This code needs a basket of at least (.+)\.$'),
    (m) => 'الكود ده محتاج إن قيمة السلة تكون ${m[1]} على الأقل.',
  ),
  (
    RegExp(r"^You've reached the maximum number of (\w[\w ]*) \((\d+)\)\.$"),
    (m) => 'وصلت للحد الأقصى (${m[2]}).',
  ),
  (RegExp(r'^Unknown sport "(.*)"\.$'), (m) => 'الرياضة "${m[1]}" مش معروفة.'),
  (
    RegExp(r'^Unknown category "(.*)" for sport "(.*)"\.$'),
    (m) => 'التصنيف "${m[1]}" مش موجود في رياضة "${m[2]}".',
  ),
  (
    RegExp(r'^Unsupported country code: (.+)\.$'),
    (m) => 'كود الدولة ${m[1]} مش مدعوم.',
  ),
];

const Map<String, String> _exact = {
  // ---------------------------------------------------------------- app
  'Could not reach the server. Check your connection.':
      'مش قادرين نوصل للسيرفر. اتأكد من الإنترنت.',
  'The server took too long to respond.': 'السيرفر اتأخر في الرد. جرّب تاني.',
  'You are not signed in.': 'إنت مش مسجّل دخول.',
  'This account type is not supported in this app.':
      'نوع الحساب ده مش مدعوم في التطبيق.',
  'Something went wrong. Please try again.': 'حصلت مشكلة. جرّب تاني بعد شوية.',

  // ------------------------------------------------------ auth & account
  'Invalid credentials.': 'البيانات اللي دخلتها غلط.',
  'Incorrect password.': 'كلمة السر غلط.',
  'Current password is incorrect.': 'كلمة السر الحالية غلط.',
  'Invalid or expired refresh token.': 'انتهت جلستك. سجّل الدخول تاني.',
  'Invalid or expired reset token.':
      'رابط استرجاع كلمة السر غلط أو انتهت صلاحيته.',
  'This account has been suspended.': 'الحساب ده موقوف.',
  'An account with this email already exists.':
      'فيه حساب مسجّل بالإيميل ده بالفعل.',
  'An account with this phone number already exists.':
      'فيه حساب مسجّل برقم الموبايل ده بالفعل.',
  'Admin accounts cannot be self-deleted.': 'حساب الأدمن مينفعش يتمسح من هنا.',
  'User not found.': 'المستخدم مش موجود.',
  'phone must be 6-14 digits, without a leading 0 or dial code.':
      'رقم الموبايل لازم يكون من 6 لـ 14 رقم، من غير صفر في الأول ومن غير كود الدولة.',
  'phone must be a valid Egyptian mobile number.': 'اكتب رقم موبايل مصري صحيح.',
  'number must be digits, optionally starting with +.':
      'الرقم لازم يكون أرقام بس، وممكن يبدأ بـ +.',
  'whatsappNumber must be digits, optionally starting with +.':
      'رقم الواتساب لازم يكون أرقام بس، وممكن يبدأ بـ +.',

  // ------------------------------------------------------- permissions
  'You do not have permission to do this for this club.':
      'معندكش صلاحية تعمل ده في النادي ده. اطلب من النادي يفعّلها لك من صفحة المدربين.',
  'You do not have access to this club.': 'معندكش صلاحية على النادي ده.',
  'You do not have access to this resource.': 'معندكش صلاحية تفتح ده.',
  'You do not have access to this comment.': 'معندكش صلاحية على التعليق ده.',
  'Only a moderator can change a post’s visibility.':
      'المشرف بس اللي يقدر يخفي أو يظهر المنشور.',
  'You can only delete your own posts.': 'تقدر تمسح منشوراتك إنت بس.',
  'This order belongs to another account.': 'الطلب ده تبع حساب تاني.',

  // ------------------------------------------------------------ not found
  'Achievement not found.': 'الإنجاز مش موجود.',
  'Banner not found.': 'البانر مش موجود.',
  'Category not found.': 'التصنيف مش موجود.',
  'Parent category not found.': 'التصنيف الرئيسي مش موجود.',
  'Club not found.': 'النادي مش موجود.',
  'Coach not found.': 'المدرب مش موجود.',
  'Coach not found on your staff.': 'المدرب ده مش في الجهاز الفني بتاعك.',
  'Comment not found.': 'التعليق مش موجود.',
  'Coupon not found.': 'الكوبون مش موجود.',
  'Event not found.': 'الحدث مش موجود.',
  'Image not found on this product.': 'الصورة مش موجودة في المنتج ده.',
  'Invitation not found.': 'الدعوة مش موجودة.',
  'Match not found.': 'المباراة مش موجودة.',
  'Media item not found.': 'الملف مش موجود.',
  'Membership not found.': 'العضوية مش موجودة.',
  'Notification not found.': 'الإشعار مش موجود.',
  'Order not found.': 'الطلب مش موجود.',
  'Participant not found.': 'المشارك مش موجود.',
  'Player not found.': 'اللاعب مش موجود.',
  'Post not found.': 'المنشور مش موجود.',
  'Product not found.': 'المنتج مش موجود.',
  'Shipping zone not found.': 'منطقة الشحن مش موجودة.',
  'Social link not found.': 'الرابط مش موجود.',
  'Subscription not found.': 'الاشتراك مش موجود.',
  'Training group not found.': 'المجموعة دي مش موجودة أو اتحذفت.',
  'Training session not found.': 'التدريب ده مش موجود أو اتحذف.',
  'You do not coach this group.': 'أنت مش مدرب المجموعة دي.',
  'This player is not in this group.': 'اللاعب ده مش في المجموعة دي.',
  'Attendance can only be recorded on or after the training day.':
      'الحضور بيتسجل يوم التدريب أو بعده.',
  'Training must end after it starts.':
      'ميعاد نهاية التدريب لازم يكون بعد بدايته.',
  'The same training time is listed twice.': 'نفس الميعاد متكرر مرتين.',
  'Tournament not found.': 'البطولة مش موجودة.',
  'Video not found.': 'الفيديو مش موجود.',
  'City not found in this governorate.': 'المدينة مش موجودة في المحافظة دي.',
  'That code does not exist.': 'الكود ده مش موجود.',

  // ---------------------------------------------- clubs, players, coaches
  'Provide either a club code or a club id.': 'اكتب كود النادي.',
  'Provide either a coach code or a coach id.': 'اكتب كود المدرب.',
  'Provide either a player code or a player id.': 'اكتب كود اللاعب.',
  'You cannot invite yourself.': 'مينفعش تبعت دعوة لنفسك.',
  'There is already a pending invitation between this club and this coach.':
      'فيه دعوة لسه مستنية رد بين النادي ده والمدرب ده.',
  'There is already a pending invitation between this club and this player.':
      'فيه دعوة لسه مستنية رد بين النادي ده واللاعب ده.',
  'This invitation has already been resolved.': 'الدعوة دي اترد عليها خلاص.',
  'This invitation has expired.': 'الدعوة دي انتهت صلاحيتها.',
  'This coach is already on this club’s staff.':
      'المدرب ده موجود بالفعل في الجهاز الفني للنادي.',
  'This player already belongs to a club.': 'اللاعب ده تابع لنادي بالفعل.',
  'This player is not in your club.': 'اللاعب ده مش في ناديك.',
  'This player is not managed by your club.': 'اللاعب ده مش تابع لإدارة ناديك.',
  'Some players are not in this club.': 'فيه لاعبين مش في النادي ده.',
  'This player account has no phone number on file.':
      'حساب اللاعب ده مفيهوش رقم موبايل.',
  'Select at least one player.': 'اختار لاعب واحد على الأقل.',
  'Pick at least one player.': 'اختار لاعب واحد على الأقل.',
  'You must have a player profile before posting.':
      'لازم تعمل ملف لاعب الأول قبل ما تنشر.',
  'You must have a player profile before uploading a video.':
      'لازم تعمل ملف لاعب الأول قبل ما ترفع فيديو.',
  'You have already saved this player.': 'إنت حافظ اللاعب ده بالفعل.',
  'You have not saved this player.': 'إنت مش حافظ اللاعب ده.',
  'No profile photo to remove.': 'مفيش صورة بروفايل عشان تتمسح.',
  'The name is too long.': 'الاسم طويل جدًا.',

  // --------------------------------------------------------- subscriptions
  'A payment cannot be dated in the future.':
      'تاريخ الدفعة مينفعش يكون بعد النهارده.',
  'The payment is more than what is left to pay.':
      'المبلغ أكبر من الباقي على اللاعب.',
  'This subscription just changed. Please try again.':
      'الاشتراك اتغيّر دلوقتي. جرّب تاني.',
  'An entry cannot be dated in the future.':
      'مينفعش تسجّل حركة بتاريخ لسه ماجاش.',
  'This category does not belong to this kind of entry.':
      'البند ده مش مناسب لنوع الحركة. اختار بند تاني.',
  'Entry not found.': 'الحركة دي مش موجودة.',
  'This entry was already cancelled.': 'الحركة دي ملغية بالفعل.',
  'Payment not found.': 'الدفعة دي مش موجودة.',
  'This payment was already cancelled.': 'الدفعة دي ملغية بالفعل.',
  'Cancel the payments of this subscription before deleting it.':
      'الاشتراك ده عليه دفعات. الغيها الأول وبعدين احذفه.',
  'This player has no subscription to renew.':
      'اللاعب ده معندوش اشتراك عشان يتجدد.',
  'This player was already reminded today.':
      'اللاعب ده اتبعتله تذكير النهارده بالفعل.',
  'paidMinor cannot exceed amountMinor.':
      'المبلغ المدفوع مينفعش يكون أكبر من قيمة الاشتراك.',
  'The end date must be after the start.':
      'تاريخ النهاية لازم يكون بعد تاريخ البداية.',
  'endDate must not be before startDate.':
      'تاريخ النهاية لازم يكون بعد تاريخ البداية.',

  // ------------------------------------------------ calendar & match stats
  'This event does not belong to your club.': 'الحدث ده مش تبع ناديك.',
  'You are not part of this event.': 'إنت مش مشارك في الحدث ده.',
  'Match stats can only be recorded for MATCH events.':
      'إحصائيات المباراة بتتسجل للمباريات بس.',
  'Match stats can only be recorded once the event has started.':
      'إحصائيات المباراة بتتسجل بعد ما المباراة تبدأ.',
  'date must be YYYY-MM-DD.': 'التاريخ مش صحيح.',
  'startDate must be YYYY-MM-DD.': 'تاريخ البداية مش صحيح.',
  'endDate must be YYYY-MM-DD.': 'تاريخ النهاية مش صحيح.',
  'month must be in YYYY-MM format.': 'الشهر مش صحيح.',
  'time must be HH:mm.': 'الوقت مش صحيح.',
  'startTime must be in HH:mm format.': 'وقت البداية مش صحيح.',
  'endTime must be in HH:mm format.': 'وقت النهاية مش صحيح.',

  // ------------------------------------------------------------ tournaments
  'name, participantType and format are required.':
      'اكتب اسم البطولة واختار نوع المشاركين والنظام.',
  'A team name is required.': 'اكتب اسم الفريق.',
  'The captain must be one of the team.': 'الكابتن لازم يكون من لاعبين الفريق.',
  'In an individual tournament each participant is one player.':
      'في البطولة الفردية كل مشارك لاعب واحد.',
  'Add at least two participants first.': 'ضيف مشاركين اتنين على الأقل الأول.',
  'A participant cannot play itself.': 'المشارك مينفعش يلعب قدام نفسه.',
  'Both sides must be participants in this tournament.':
      'الطرفين لازم يكونوا مشاركين في البطولة دي.',
  'Both sides must be in the same group.':
      'الطرفين لازم يكونوا في نفس المجموعة.',
  'Both sides of this match are not set yet.': 'طرفين المباراة دي لسه متحددوش.',
  'Generate the schedule first.': 'اعمل جدول المباريات الأول.',
  'Groups need at least two groups.':
      'نظام المجموعات محتاج مجموعتين على الأقل.',
  'Results are already in. Clear them before regenerating the schedule.':
      'فيه نتايج متسجلة. امسحها الأول قبل ما تعمل الجدول من جديد.',
  'Clear the match results before deleting the schedule.':
      'امسح نتايج المباريات الأول قبل ما تمسح الجدول.',
  'Clear the next match’s result first.':
      'امسح نتيجة المباراة اللي بعدها الأول.',
  'This cannot change once the schedule exists. Delete the schedule first.':
      'مينفعش تغيّر ده بعد ما الجدول يتعمل. امسح الجدول الأول.',
  'Remove the participants before changing the participant type.':
      'شيل المشاركين الأول قبل ما تغيّر نوع المشاركين.',
  'The knockout stage has started — group results can no longer change.':
      'الأدوار الإقصائية بدأت، ومينفعش تغيّر نتايج المجموعات دلوقتي.',
  'Later knockout rounds are decided by results.':
      'الأدوار الإقصائية اللي بعد كده بتتحدد بالنتايج.',
  'Sides cannot change once results are in.':
      'مينفعش تغيّر الطرفين بعد ما النتايج تتسجل.',
  'The sides of a played match or a bye cannot change.':
      'مينفعش تغيّر طرفين مباراة اتلعبت أو تأهل مباشر.',
  'A bye has no result.': 'التأهل المباشر ملوش نتيجة.',
  'There is no result to clear.': 'مفيش نتيجة عشان تتمسح.',
  'The order must list every participant exactly once.':
      'الترتيب لازم يكون فيه كل مشارك مرة واحدة بس.',
  'Scoring by sets is for individual tournaments.':
      'التسجيل بالأشواط للبطولات الفردية بس.',
  'The number of sets must be odd.': 'عدد الأشواط لازم يكون فردي.',
  'bestOf must be 1, 3, 5 or 7.': 'عدد الأشواط لازم يكون 1 أو 3 أو 5 أو 7.',
  'The set cap must be above the points per set.':
      'الحد الأقصى للشوط لازم يكون أكبر من نقاط الشوط.',

  // ------------------------------------------------------- feed & videos
  'Choose a sport for this post.': 'اختار رياضة للمنشور.',
  'Set your sport on your profile before posting, or choose one.':
      'حدد رياضتك في البروفايل أو اختار رياضة قبل ما تنشر.',
  'Set your sport on your profile before uploading a video.':
      'حدد رياضتك في البروفايل قبل ما ترفع فيديو.',
  'Feed item kind must be PHOTO or VIDEO.': 'نوع المنشور مش صحيح.',
  'You have already liked this post.': 'إنت عامل لايك للمنشور ده بالفعل.',
  'You have already liked this video.': 'إنت عامل لايك للفيديو ده بالفعل.',
  'You have not liked this post.': 'إنت مش عامل لايك للمنشور ده.',
  'You have not liked this video.': 'إنت مش عامل لايك للفيديو ده.',
  'A file is required.': 'اختار ملف الأول.',
  "The uploaded file's content does not match its declared type.":
      'محتوى الملف مش مطابق لنوعه.',

  // ------------------------------------------------------------------ store
  'One of the items in your cart just sold out.':
      'فيه منتج في السلة خلص من المخزون.',
  'One of the options in your cart is no longer available.':
      'فيه اختيار في السلة مبقاش متاح.',
  'One of the products in your cart is no longer available.':
      'فيه منتج في السلة مبقاش متاح.',
  'We do not deliver to that city.': 'مش بنوصّل للمدينة دي.',
  'We do not deliver to that governorate.': 'مش بنوصّل للمحافظة دي.',
  'Choose a city for that governorate.': 'اختار مدينة في المحافظة دي.',
  'City is required.': 'اختار المدينة.',
  'This code has been fully used.': 'الكود ده خلص استخدامه.',
  'This code has expired.': 'الكود ده انتهت صلاحيته.',
  'This code is no longer active.': 'الكود ده مبقاش شغال.',
  'This code is no longer available.': 'الكود ده مبقاش متاح.',
  'This code is not available yet.': 'الكود ده لسه مش متاح.',
  'A coupon with that code already exists.': 'فيه كوبون بالكود ده بالفعل.',
  'A coupon code cannot be changed — deactivate this one and create another.':
      'مينفعش تغيّر كود الكوبون. اقفل الكوبون ده واعمل واحد جديد.',
  'A percentage discount cannot exceed 100.': 'نسبة الخصم مينفعش تزيد عن 100.',
  'A category cannot be its own parent.': 'التصنيف مينفعش يكون تابع لنفسه.',
  'Add that colour to the product before uploading its photos.':
      'ضيف اللون للمنتج الأول قبل ما ترفع صوره.',
  'A zone with that code already exists.': 'فيه منطقة شحن بالكود ده بالفعل.',
  'A zone code cannot be changed once created — deactivate it and add a new one.':
      'مينفعش تغيّر كود المنطقة. اقفلها وضيف واحدة جديدة.',
  'A city with that code already exists in this governorate.':
      'فيه مدينة بالكود ده في المحافظة دي بالفعل.',
  'The desktop image cannot be removed — replace it, or deactivate the banner.':
      'مينفعش تمسح صورة الكمبيوتر. غيّرها أو اقفل البانر.',
  'compareAtPriceMinor must be greater than priceMinor — it is the struck-through original price.':
      'السعر قبل الخصم لازم يكون أكبر من السعر الحالي.',
  'minPriceMinor cannot exceed maxPriceMinor.':
      'أقل سعر مينفعش يكون أكبر من أعلى سعر.',
  'code must be letters, digits and hyphens only.':
      'الكود لازم يكون حروف وأرقام وشرطة (-) بس.',
  'code must be lowercase letters, digits and hyphens only.':
      'الكود لازم يكون حروف إنجليزي صغيرة وأرقام وشرطة (-) بس.',
  'hex must look like #a1b2c3.': 'كود اللون لازم يكون بالشكل ده: #a1b2c3.',
  'linkPath must be a store path such as /c/men or /p/black-cargo-shorts.':
      'الرابط لازم يكون صفحة في المتجر، زي /c/men.',
  'slot must be "desktop" or "mobile".': 'اختار كمبيوتر أو موبايل.',
};
