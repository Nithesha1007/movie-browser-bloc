import 'package:biz_bharath_app/features/shared_widget.dart';
import 'package:flutter/material.dart';
import '../../main.dart';
// ── Dynamic theming imports — adjust these paths to match your project ──
import '../../providers/theme_provider.dart'; // ThemeScope, ThemeNotifier
import '../core/theme/theme_utils.dart'; // context.primaryColor, context.cardColor, etc.
import 'package:biz_bharath_app/providers/font_provider.dart'; // appFontStyle()
import 'package:biz_bharath_app/gen_l10n/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  bool _isTamilLocale(BuildContext context) {
    return Localizations.localeOf(context).languageCode.toLowerCase() == 'ta';
  }

  double _adaptiveFontSize(BuildContext context, double baseSize) {
    return _isTamilLocale(context) ? baseSize - 1.5 : baseSize;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeScope.of(context),
      builder: (context, _) {
        final loc = AppLocalizations.of(context)!;
        return Scaffold(
          backgroundColor: context.backgroundColor,
          appBar: BizAppBar(showSearch: false),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(context, loc),
                _buildJourneySection(context, loc),
                _buildValuesSection(context, loc),
                _buildStatsSection(context, loc),
                _buildTeamSection(context, loc),
                _buildCTASection(context, loc),
                const BizFooter(),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Hero ──────────────────────────────────────
  Widget _buildHeroSection(BuildContext context, AppLocalizations loc) {
    return Container(
      color: context.backgroundColor,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              loc.aboutMissionBadge,
              style: appFontStyle(
                context: context,
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: RichText(
              text: TextSpan(
                style: appFontStyle(
                  context: context,
                  fontSize: _adaptiveFontSize(context, 30),
                  fontWeight: FontWeight.w900,
                  color: context.textPrimary,
                  height: 1.1,
                ),
                children: [
                  TextSpan(text: loc.aboutHeroTitlePart1),
                  TextSpan(
                    text: loc.aboutHeroTitlePart2,
                    style: appFontStyle(
                      context: context,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: _adaptiveFontSize(context, 30),
                    ),
                  ),
                  TextSpan(text: loc.aboutHeroTitlePart3),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              loc.aboutHeroDescription,
              style: appFontStyle(
                context: context,
                color: context.textSecondary,
                fontSize: _adaptiveFontSize(context, 14),
                height: 1.65,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Team avatars + stat
          Row(
            children: [
              SizedBox(
                width: 80,
                height: 44,
                child: Stack(
                  children: [
                    _avatar(0, const Color(0xFF1e40af)),
                    Positioned(
                      left: 26,
                      child: _avatar(1, const Color(0xFF7c3aed)),
                    ),
                    Positioned(
                      left: 52,
                      child: _avatar(2, const Color(0xFF059669)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(
                        loc.aboutBusinessCountStat,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appFontStyle(
                          context: context,
                          color: context.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: _adaptiveFontSize(context, 14),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(
                        loc.aboutBusinessCountSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: appFontStyle(
                          context: context,
                          color: context.textSecondary,
                          fontSize: _adaptiveFontSize(context, 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Hero image
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: const Color(0xFF1e3a8a),
            ),
            clipBehavior: Clip.hardEdge,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ...List.generate(
                  6,
                  (i) => Positioned(
                    left: (i % 3) * 130.0 - 30,
                    top: (i ~/ 3) * 110.0 - 20,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04 + (i * 0.01)),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.groups_outlined,
                        color: Colors.white,
                        size: 52,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        loc.aboutHeroImageCaption,
                        style: appFontStyle(
                          context: context,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(int index, Color color) {
    // NOTE: single-letter avatar initials — not translated (symbolic, not UI copy)
    const initials = ['A', 'B', 'C'];
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: const Border.fromBorderSide(
          BorderSide(color: Colors.white, width: 2),
        ),
      ),
      child: Center(
        child: Text(
          initials[index],
          // No context available in this static helper — use without context
          style: appFontStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  // ── Journey Timeline ──────────────────────────
  Widget _buildJourneySection(BuildContext context, AppLocalizations loc) {
    final milestones = [
      {
        'year': loc.milestone1Year,
        'title': loc.milestone1Title,
        'desc': loc.milestone1Desc,
        'color': Theme.of(context).primaryColor,
      },
      {
        'year': loc.milestone2Year,
        'title': loc.milestone2Title,
        'desc': loc.milestone2Desc,
        'color': const Color(0xFF1e40af),
      },
      {
        'year': loc.milestone3Year,
        'title': loc.milestone3Title,
        'desc': loc.milestone3Desc,
        'color': AppColors.flagGreen,
      },
    ];

    return Container(
      color: context.cardColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            loc.aboutJourneyTitle,
            style: appFontStyle(
              context: context,
              color: context.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 20),
          ...milestones.map((m) => _journeyCard(context, m)),
        ],
      ),
    );
  }

  Widget _journeyCard(BuildContext context, Map<String, dynamic> m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m['year'] as String,
            style: appFontStyle(
              context: context,
              color: (m['color'] as Color).withOpacity(0.25),
              fontWeight: FontWeight.w900,
              fontSize: 42,
              height: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            m['title'] as String,
            style: appFontStyle(
              context: context,
              color: context.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            m['desc'] as String,
            style: appFontStyle(
              context: context,
              color: context.textSecondary,
              fontSize: 13,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  // ── Values ────────────────────────────────────
  Widget _buildValuesSection(BuildContext context, AppLocalizations loc) {
    final values = [
      {
        'icon': Icons.lightbulb_outline,
        'title': loc.value1Title,
        'desc': loc.value1Desc,
        'large': true,
      },
      {
        'icon': Icons.shield_outlined,
        'title': loc.value2Title,
        'desc': loc.value2Desc,
        'large': false,
      },
      {
        'icon': Icons.groups_outlined,
        'title': loc.value3Title,
        'desc': loc.value3Desc,
        'large': false,
      },
    ];

    return Container(
      color: context.backgroundColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(loc.aboutValuesSectionLabel),
          const SizedBox(height: 6),
          Text(
            loc.aboutValuesTitle,
            style: appFontStyle(
              context: context,
              color: context.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 20),
          ...values.map(
            (v) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      v['icon'] as IconData,
                      color: Theme.of(context).primaryColor,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    v['title'] as String,
                    style: appFontStyle(
                      context: context,
                      color: context.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: (v['large'] as bool) ? 20 : 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    v['desc'] as String,
                    style: appFontStyle(
                      context: context,
                      color: context.textSecondary,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats ─────────────────────────────────────
  Widget _buildStatsSection(BuildContext context, AppLocalizations loc) {
    final stats = [
      {'value': loc.stat1Value, 'label': loc.stat1Label},
      {'value': loc.stat2Value, 'label': loc.stat2Label},
      {'value': loc.stat3Value, 'label': loc.stat3Label},
      {'value': loc.stat4Value, 'label': loc.stat4Label},
    ];

    return Container(
      color: const Color(0xFF111827),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        children: stats
            .map(
              (s) => ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      s['value']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appFontStyle(
                        context: context,
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w900,
                        fontSize: _adaptiveFontSize(context, 30),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s['label']!.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: appFontStyle(
                        context: context,
                        color: Colors.white.withOpacity(0.55),
                        fontWeight: FontWeight.w900,
                        fontSize: _adaptiveFontSize(context, 9),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── Team ──────────────────────────────────────
  Widget _buildTeamSection(BuildContext context, AppLocalizations loc) {
    final team = [
      {
        'name': 'Arjun Verma',
        'role': loc.teamRoleCeo,
        'color': const Color(0xFF1e40af),
      },
      {
        'name': 'Priya Nair',
        'role': loc.teamRoleCto,
        'color': const Color(0xFF7c3aed),
      },
      {
        'name': 'Rajan Pillai',
        'role': loc.teamRoleGrowth,
        'color': AppColors.flagGreen,
      },
      {
        'name': 'Meera Shah',
        'role': loc.teamRoleDesign,
        'color': const Color(0xFFe11d48),
      },
    ];

    return Container(
      color: context.cardColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(loc.aboutTeamSectionLabel),
          const SizedBox(height: 6),
          Text(
            loc.aboutTeamTitle,
            style: appFontStyle(
              context: context,
              color: context.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.9,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: team.length,
            itemBuilder: (ctx, i) {
              final member = team[i];
              return Container(
                decoration: BoxDecoration(
                  color: context.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.borderColor),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: (member['color'] as Color),
                        shape: BoxShape.circle,
                        border: const Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 3),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          (member['name'] as String)[0],
                          style: appFontStyle(
                            context: ctx,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      member['name'] as String,
                      style: appFontStyle(
                        context: ctx,
                        color: context.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member['role'] as String,
                      style: appFontStyle(
                        context: ctx,
                        color: context.textSecondary,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── CTA ───────────────────────────────────────
  Widget _buildCTASection(BuildContext context, AppLocalizations loc) {
    return Container(
      color: context.backgroundColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: appFontStyle(
                  context: context,
                  fontSize: _adaptiveFontSize(context, 28),
                  fontWeight: FontWeight.w900,
                  color: context.textPrimary,
                  height: 1.1,
                ),
                children: [
                  TextSpan(text: loc.aboutCtaTitlePart1),
                  TextSpan(
                    text: loc.aboutCtaTitlePart2,
                    style: appFontStyle(
                      context: context,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: _adaptiveFontSize(context, 28),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              loc.aboutCtaDescription,
              textAlign: TextAlign.center,
              style: appFontStyle(
                context: context,
                color: context.textSecondary,
                fontSize: _adaptiveFontSize(context, 13),
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/contact'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
              child: Text(
                loc.talkToSalesButton,
                style: appFontStyle(
                  context: context,
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// NEW KEYS:
// aboutMissionBadge | Our Mission | हमारा मिशन | எங்கள் நோக்கம்
// aboutHeroTitlePart1 | Empowering  | सशक्त बनाना  | அதிகாரமளித்தல் 
// aboutHeroTitlePart2 | Connections | संबंधों को | இணைப்புகளை
// aboutHeroTitlePart3 | \nBetween India's Best. | \nभारत के सर्वश्रेष्ठ के बीच। | \nஇந்தியாவின் சிறந்தவர்களுக்கு இடையே.
// aboutHeroDescription | At BizBharat, we believe the right connection can change the trajectory of a business. Our platform is built to eliminate the noise and help users discover trusted businesses instantly. | बिज़भारत में, हमारा मानना है कि सही संबंध किसी व्यवसाय की दिशा बदल सकता है। हमारा प्लेटफ़ॉर्म शोर को खत्म करने और उपयोगकर्ताओं को तुरंत विश्वसनीय व्यवसाय खोजने में मदद करने के लिए बनाया गया है। | பிஸ்பாரத்தில், சரியான தொடர்பு ஒரு வணிகத்தின் திசையை மாற்றக்கூடும் என்று நாங்கள் நம்புகிறோம். சத்தத்தை நீக்கி, நம்பகமான வணிகங்களை உடனடியாகக் கண்டறிய பயனர்களுக்கு உதவும் வகையில் எங்கள் தளம் உருவாக்கப்பட்டுள்ளது.
// aboutBusinessCountStat | 50,000+ Businesses | 50,000+ व्यवसाय | 50,000+ வணிகங்கள்
// aboutBusinessCountSubtitle | Driving India's growth daily | रोज़ भारत की वृद्धि को गति देना | இந்தியாவின் வளர்ச்சியை தினமும் இயக்குகிறது
// aboutHeroImageCaption | Building India Together | साथ मिलकर भारत का निर्माण | இந்தியாவை ஒன்றாக கட்டியெழுப்புதல்
// aboutJourneyTitle | Our Journey | हमारी यात्रा | எங்கள் பயணம்
// milestone1Year | 2018 | 2018 | 2018
// milestone1Title | The Genesis | शुरुआत | தொடக்கம்
// milestone1Desc | BizBharat began with a vision to simplify business discovery and build a trusted ecosystem for local businesses across India. | बिज़भारत की शुरुआत व्यवसाय खोज को सरल बनाने और भारत भर के स्थानीय व्यवसायों के लिए एक विश्वसनीय इकोसिस्टम बनाने की दृष्टि के साथ हुई। | வணிகக் கண்டுபிடிப்பை எளிதாக்கவும், இந்தியா முழுவதும் உள்ள உள்ளூர் வணிகங்களுக்கு நம்பகமான சுற்றுச்சூழல் அமைப்பை உருவாக்கவும் என்ற பார்வையுடன் பிஸ்பாரத் தொடங்கியது.
// milestone2Year | 2021 | 2021 | 2021
// milestone2Title | National Expansion | राष्ट्रीय विस्तार | தேசிய விரிவாக்கம்
// milestone2Desc | We expanded across 500+ cities and introduced verification systems that set the gold standard for trust in the directory space. | हमने 500+ शहरों में विस्तार किया और सत्यापन प्रणाली शुरू की जिसने डायरेक्टरी क्षेत्र में विश्वास के लिए स्वर्णिम मानक स्थापित किया। | நாங்கள் 500+ நகரங்களில் விரிவாக்கம் செய்து, அடைவு துறையில் நம்பிக்கைக்கான தங்க தரத்தை நிர்ணயிக்கும் சரிபார்ப்பு அமைப்புகளை அறிமுகப்படுத்தினோம்.
// milestone3Year | Today | आज | இன்று
// milestone3Title | Trusted by Millions | लाखों का भरोसा | மில்லியன் கணக்கானோரின் நம்பிக்கை
// milestone3Desc | With 50,000+ verified listings, BizBharat is India's most trusted business network—and we're just getting started. | 50,000+ सत्यापित लिस्टिंग के साथ, बिज़भारत भारत का सबसे भरोसेमंद व्यवसाय नेटवर्क है—और हम अभी शुरुआत ही कर रहे हैं। | 50,000+ சரிபார்க்கப்பட்ட பட்டியல்களுடன், பிஸ்பாரத் இந்தியாவின் மிகவும் நம்பகமான வணிக நெட்வொர்க் ஆகும்—இன்னும் நாங்கள் தொடங்கியிருக்கிறோம்.
// aboutValuesSectionLabel | What Drives Us | हमें क्या प्रेरित करता है | எங்களை உந்துவது என்ன
// aboutValuesTitle | Our Core Values | हमारे मूल मूल्य | எங்கள் அடிப்படை மதிப்புகள்
// value1Title | Innovation | नवाचार | புதுமை
// value1Desc | We constantly evolve our algorithms and UX to ensure the best businesses always find their ideal customers. | हम अपने एल्गोरिदम और यूएक्स को लगातार विकसित करते हैं ताकि सबसे अच्छे व्यवसाय हमेशा अपने आदर्श ग्राहकों को पा सकें। | சிறந்த வணிகங்கள் எப்போதும் தங்கள் சிறந்த வாடிக்கையாளர்களை கண்டறிய, எங்கள் அல்காரிதம்கள் மற்றும் UX-ஐ தொடர்ந்து மேம்படுத்துகிறோம்.
// value2Title | Absolute Trust | पूर्ण विश्वास | முழுமையான நம்பிக்கை
// value2Desc | Verification isn't just a badge; it's our promise of quality and legitimacy to every user. | सत्यापन सिर्फ एक बैज नहीं है; यह हर उपयोगकर्ता के लिए गुणवत्ता और वैधता का हमारा वादा है। | சரிபார்ப்பு என்பது ஒரு பேட்ஜ் மட்டும் அல்ல; இது ஒவ்வொரு பயனருக்கும் தரம் மற்றும் நம்பகத்தன்மைக்கான எங்கள் உறுதிமொழி.
// value3Title | Community First | समुदाय सबसे पहले | சமூகமே முதலில்
// value3Desc | We grow when our community grows. Their success is our primary metric. | जब हमारा समुदाय बढ़ता है तो हम बढ़ते हैं। उनकी सफलता हमारा प्रमुख मापदंड है। | எங்கள் சமூகம் வளரும்போது நாங்கள் வளர்கிறோம். அவர்களின் வெற்றியே எங்கள் முதன்மை அளவீடு.
// stat1Value | 50K+ | 50K+ | 50K+
// stat1Label | Verified Listings | सत्यापित लिस्टिंग | சரிபார்க்கப்பட்ட பட்டியல்கள்
// stat2Value | 1.2M | 1.2M | 1.2M
// stat2Label | Monthly Leads | मासिक लीड्स | மாதாந்திர லீட்ஸ்
// stat3Value | 99.9% | 99.9% | 99.9%
// stat3Label | Trust Score | ट्रस्ट स्कोर | நம்பிக்கை மதிப்பெண்
// stat4Value | 24/7 | 24/7 | 24/7
// stat4Label | Expert Support | विशेषज्ञ सहायता | நிபுணர் ஆதரவு
// aboutTeamSectionLabel | The People Behind It | इसके पीछे के लोग | இதன் பின்னணியில் உள்ளவர்கள்
// aboutTeamTitle | Meet Our Team | हमारी टीम से मिलें | எங்கள் குழுவை சந்திக்கவும்
// teamRoleCeo | CEO & Co-Founder | सीईओ और सह-संस्थापक | CEO & இணை நிறுவனர்
// teamRoleCto | CTO | सीटीओ | CTO
// teamRoleGrowth | Head of Growth | ग्रोथ प्रमुख | வளர்ச்சி தலைவர்
// teamRoleDesign | Design Lead | डिज़ाइन लीड | வடிவமைப்பு தலைவர்
// aboutCtaTitlePart1 | Ready to grow your\n | क्या आप अपना व्यवसाय\n | உங்கள் வணிகத்தை வளர்க்க\n
// aboutCtaTitlePart2 | business? | बढ़ाने के लिए तैयार हैं? | தயாரா?
// aboutCtaDescription | Join thousands of successful Indian businesses and get discovered by millions of high-intent customers every month. | हजारों सफल भारतीय व्यवसायों से जुड़ें और हर महीने लाखों उच्च-इरादे वाले ग्राहकों द्वारा खोजे जाएं। | ஆயிரக்கணக்கான வெற்றிகரமான இந்திய வணிகங்களுடன் இணையுங்கள் மற்றும் ஒவ்வொரு மாதமும் மில்லியன் கணக்கான உயர்-நோக்க வாடிக்கையாளர்களால் கண்டறியப்படுங்கள்.
// talkToSalesButton | Talk to Sales | सेल्स टीम से बात करें | விற்பனை குழுவுடன் பேசுங்கள்