# Islamic centers directory: review

Built 2026-12-24 by `build_directory.py`. Nothing here has been uploaded. To drop or accept a place, add its key to `decisions.tsv` and run the script again.

- **451 centers to list**, 82 KB of the 1 MB a Firestore document can hold
- **23 with a working calendar**, so people can follow them
- 123 with a website
- 362 tagged Shia, with nothing else to say so, not listed
- 211 name matches to confirm, not listed
- 117 of another tradition (Ismaili, Bohra, Alevi), not listed
- 4715 mosques without a calendar left out in Iran (3860), Bahrain (564), Iraq (218), Lebanon (46), Azerbaijan (27)

## Working calendars

| Center | City | Events, next 60 days | Calendar |
| --- | --- | --- | --- |
| Al Rasoul Islamic Society | Halifax, NS | 23 | `c_04176c7d34271e54ebd5f84d02660e3fc08e213320dd9a12246d00699149473c@group.calendar.google.com` |
| Al Zahra Shia Association of Waterloo Region | Kitchener, Canada | 6 | `https://www.alzahra.ca/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Al-Mahdi Islamic Community Centre | London, ON | 16 | `https://almahdicentre.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Hussaini Association of Calgary | Calgary, AB | 214 | `calgaryhussainia@gmail.com` |
| Islamic Shia Ithna-Asheri Centre | Edmonton, Canada | 29 | `https://jammat.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Jaffari Community Centre | Thornhill, ON | 29 | `https://jaffari.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Masumeen Islamic Centre | Brampton, ON | 29 | `https://jaffari.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Belal-Moschee | Hamburg, Germany | 4 | `https://belal-moschee.de/programme.ics` |
| KSIJ Dar es Salaam | Dar es Salaam, Tanzania | 52 | `https://ksijd.ar/ical` |
| Hyderi Islamic Centre | Croydon, United Kingdom | 15 | `https://hyderi.org.uk/?post_type=tribe_events&ical=1&eventDisplay=list` |
| KSIMC of London (Hujjat) | Stanmore, United Kingdom | 30 | `https://hujjat.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Muslim Khoja Shia Ithna-Asheri Community of Leicester | Leicester, United Kingdom | 18 | `https://www.mksileicester.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Zainabiya Islamic Centre | Milton Keynes, United Kingdom | 30 | `https://ksimiltonkeynes.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Alghadeer Education Foundation | Houston, TX | 3 | `https://alghadeer.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Husaynia Islamic Society of Seattle | Snohomish, WA | 24 | `https://www.husaynia.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Husseini Islamic Center | Sanford, FL | 14 | `orlandocenter.org_d557aip0njen4rml83pik2dg54@group.calendar.google.com` |
| Imam Al-Khoei Foundation | Jamaica, NY | 7 | `dh4gnma32s9i7deacue8ffj9s4@group.calendar.google.com` |
| Imam Hassan Center | Philadelphia, PA | 13 | `https://www.imamhassancenter.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Islamic Institute of Learning (IILM) | Plano, TX | 5 | `https://www.iilm.org/calendar/iilm.ics` |
| Jafaria Association of Connecticut | Middlefield, CT | 0 | `jaoct.org_ksd62omcft8cdcff1g1u3set5s@group.calendar.google.com` |
| Mahdieh Islamic Center | Philadelphia, PA | 13 | `https://www.mahdieh.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| Shi'a Ithna'asheri Jamaat of Pennsylvania (SIJPA) | Allentown, PA | 23 | `https://www.sijpa.org/?post_type=tribe_events&ical=1&eventDisplay=list` |
| West Michigan Islamic Center | Kalamazoo, MI | 1 | `programs@kwmic.org` |

## Calendars that did not work

Private: the center has to make its Google calendar public. Stale: nothing in the last 120 days or ahead.

| Center | City | Problem | Calendar | Website |
| --- | --- | --- | --- | --- |
| Al-Huda Muslim Society | Scarborough, ON | error | `https://alhudamuslimsociety.com/?post_type=tribe_events&ical=1&eventDisplay=list` | https://alhudamuslimsociety.com |
| Al-Mahdi Islamic Center (SIJNY) | Hicksville, NY | error | `https://sijny.org/?post_type=tribe_events&ical=1&eventDisplay=list` | https://sijny.org |
| Al-Sadiq/Nejaf Islamic Center | Milford, MA | stale | `c_udoc46di7a10ds06b53k0lchgg@group.calendar.google.com` | https://www.nejaf.org |
| Az-Zahra Islamic Center | Kansas City, KS | stale | `wm@az-zahra.org` | https://www.az-zahra.org |
| IEC Husaini | Glendale Heights, IL | stale | `http://www.iechusaini.org/?plugin=all-in-one-event-calendar&controller=ai1ec_exporter_controller&action=export_events` | https://www.iechusaini.org |
| Islamic Ahlulbayt Foundation of New Zealand | Auckland, New Zealand | error | `https://islam.org.nz/?post_type=tribe_events&ical=1&eventDisplay=list` | https://islam.org.nz |
| Islamic Jaffaria Association of Miami | Hialeah Gardens, FL | stale | `7ea865bc48191a1c96b9a0db0af478a1cd76c399a51b1b5f5734b57711d0fc49@group.calendar.google.com` | https://ijamiami.org |
| Masjid Al-Nabi | West Covina, CA | error | `https://hejrat.org/?post_type=tribe_events&ical=1&eventDisplay=list` | https://hejrat.org |
| Masjid & Imambargah Shuhdae Karbala | London, United Kingdom | error | `https://shuhdaekarbala.org.uk/?post_type=tribe_events&ical=1&eventDisplay=list` | https://shuhdaekarbala.org.uk |
| Panjtan Society of Victoria | St Albans, Australia | error | `https://panjtan.org.au/?post_type=tribe_events&ical=1&eventDisplay=list` | https://panjtan.org.au |
| SIIJLA Huseini Imambara | Pico Rivera, CA | error | `https://www.lajamaat.org/?post_type=tribe_events&ical=1&eventDisplay=list` | https://www.lajamaat.org |
| Yaseen Educational Foundation | Anaheim, CA | error | `https://yaseened.org/?post_type=tribe_events&ical=1&eventDisplay=list` | https://yaseened.org |

## By country

| Country | Listed | With a website | With a calendar |
| --- | --- | --- | --- |
| Pakistan | 181 | 0 | 0 |
| United States | 153 | 72 | 10 |
| Canada | 31 | 16 | 7 |
| United Kingdom | 26 | 15 | 4 |
| Germany | 14 | 7 | 1 |
| India | 13 | 0 | 0 |
| Tanzania | 4 | 1 | 1 |
| Austria | 3 | 1 | 0 |
| Australia | 3 | 2 | 0 |
| Syria | 3 | 0 | 0 |
| Kuwait | 3 | 1 | 0 |
| Afghanistan | 3 | 0 | 0 |
| Brazil | 2 | 1 | 0 |
| Italy | 1 | 1 | 0 |
| United Arab Emirates | 1 | 0 | 0 |
| Spain | 1 | 1 | 0 |
| Sweden | 1 | 1 | 0 |
| New Zealand | 1 | 1 | 0 |
| Indonesia | 1 | 1 | 0 |
| Myanmar | 1 | 0 | 0 |
| France | 1 | 1 | 0 |
| Somalia | 1 | 0 | 0 |
| Kenya | 1 | 0 | 0 |
| Bangladesh | 1 | 0 | 0 |
| Turkey | 1 | 1 | 0 |

What the search for calendars found: none 403, ok 23, site down 12, error 8, stale 4, robots 1.

## Tagged Shia only

OpenStreetMap says Shia, but the name does not and there is no website. Some are mistakes. Listed only once `decisions.tsv` says yes.

| Name | City | Website | Key | |
| --- | --- | --- | --- | --- |
| Aba Salih Worship Place | Kabul, Afghanistan |  | `osm:w939338159` | [map](https://www.openstreetmap.org/way/939338159) |
| Abul Fazl Shrine | Kabul, Afghanistan |  | `osm:w560974561` | [map](https://www.openstreetmap.org/way/560974561) |
| Alghadir chihil Bakhtoye Pashi | Afghanistan |  | `osm:w1210243935` | [map](https://www.openstreetmap.org/way/1210243935) |
| Ashka Mosque | Afghanistan |  | `osm:w1212713848` | [map](https://www.openstreetmap.org/way/1212713848) |
| Bagher-al-olom | kabul, Afghanistan |  | `osm:n4351090616` | [map](https://www.openstreetmap.org/node/4351090616) |
| Diktoor Mosque | Afghanistan |  | `osm:n8960766415` | [map](https://www.openstreetmap.org/node/8960766415) |
| Emam Hussain Mosque | Kabul, Afghanistan |  | `osm:n8983480450` | [map](https://www.openstreetmap.org/node/8983480450) |
| Emam Zaman | Afghanistan |  | `osm:w1209270099` | [map](https://www.openstreetmap.org/way/1209270099) |
| Gozar-e-Sayed Abad Mosque | Kunduz, Afghanistan |  | `osm:w1356215615` | [map](https://www.openstreetmap.org/way/1356215615) |
| Jaghoriha Mosque | Kabul, Afghanistan |  | `osm:n10554036945` | [map](https://www.openstreetmap.org/node/10554036945) |
| Kariz Ashka Mosque | Afghanistan |  | `osm:n11235519356` | [map](https://www.openstreetmap.org/node/11235519356) |
| Masjed Baqerul Olum | Kabul, Afghanistan |  | `osm:n8946006964` | [map](https://www.openstreetmap.org/node/8946006964) |
| Masjed Saidushuhada | Kabul, Afghanistan |  | `osm:n8945940225` | [map](https://www.openstreetmap.org/node/8945940225) |
| Mir Baqir Shrine | Afghanistan |  | `osm:n13596746660` | [map](https://www.openstreetmap.org/node/13596746660) |
| Muslim Mosque | kabul Afghanistan, Afghanistan |  | `osm:w744599409` | [map](https://www.openstreetmap.org/way/744599409) |
| Nalgag mosque | Afghanistan |  | `osm:n8972656773` | [map](https://www.openstreetmap.org/node/8972656773) |
| Nili Grand Mosque | Nili, Afghanistan |  | `osm:w1093783984` | [map](https://www.openstreetmap.org/way/1093783984) |
| Pidgah | Afghanistan |  | `osm:w1197259195` | [map](https://www.openstreetmap.org/way/1197259195) |
| Rasol Akram Mosque | Afghanistan |  | `osm:w781779443` | [map](https://www.openstreetmap.org/way/781779443) |
| Sabzak Mosque | Afghanistan |  | `osm:w1214721767` | [map](https://www.openstreetmap.org/way/1214721767) |
| Safidnil Ulya Mosque | Afghanistan |  | `osm:n12498295240` | [map](https://www.openstreetmap.org/node/12498295240) |
| Sakhi Shrine | Kabul, Afghanistan |  | `osm:w793260749` | [map](https://www.openstreetmap.org/way/793260749) |
| Shah Joye Mosque | Afghanistan |  | `osm:n11212058907` | [map](https://www.openstreetmap.org/node/11212058907) |
| Takya Khana Chindawol | Kabul, Afghanistan |  | `osm:w560977491` | [map](https://www.openstreetmap.org/way/560977491) |
| Tay Rabat Mosque | Afghanistan |  | `osm:n8958893049` | [map](https://www.openstreetmap.org/node/8958893049) |
| Teflan Muslim Mosque | Kabul, Afghanistan |  | `osm:w970658664` | [map](https://www.openstreetmap.org/way/970658664) |
| Toghay mosque | Afghanistan |  | `osm:n8960824808` | [map](https://www.openstreetmap.org/node/8960824808) |
| Toghlogh Mosque | Afghanistan |  | `osm:w1210247145` | [map](https://www.openstreetmap.org/way/1210247145) |
| Waliasr Naiqol | Afghanistan |  | `osm:n11204147026` | [map](https://www.openstreetmap.org/node/11204147026) |
| Zainab Kobra Mosque | Afghanistan |  | `osm:w1214764771` | [map](https://www.openstreetmap.org/way/1214764771) |
| تکیه خانه دشتک / داوود خان مېنه | Afghanistan |  | `osm:w1582279256` | [map](https://www.openstreetmap.org/way/1582279256) |
| زیارتگاه سید احمد کبیر | Kabul, Afghanistan |  | `osm:w1150842180` | [map](https://www.openstreetmap.org/way/1150842180) |
| قبرستان | Afghanistan |  | `osm:w1283889607` | [map](https://www.openstreetmap.org/way/1283889607) |
| قبرستان مردم سادات | Afghanistan |  | `osm:w1283889608` | [map](https://www.openstreetmap.org/way/1283889608) |
| قبرستان منطقه کارته سه مجاهد | Afghanistan |  | `osm:w1257971320` | [map](https://www.openstreetmap.org/way/1257971320) |
| قبرستانی میانه جلگه بهادر | Afghanistan |  | `osm:w1410842218` | [map](https://www.openstreetmap.org/way/1410842218) |
| مسجد امام حسین | Kabul, Afghanistan |  | `osm:n10553922641` | [map](https://www.openstreetmap.org/node/10553922641) |
| مسجد چهارشنبه | Afghanistan |  | `osm:n11212058969` | [map](https://www.openstreetmap.org/node/11212058969) |
| مسجدبرادران نونه و دغی | Afghanistan |  | `osm:n11212029525` | [map](https://www.openstreetmap.org/node/11212029525) |
| مسجدقرباننظر | Afghanistan |  | `osm:n14414899388` | [map](https://www.openstreetmap.org/node/14414899388) |
| مسجید ابالفضل العباس (ع) معروف به مسجید ده شابیگ | Afghanistan |  | `osm:n11912093740` | [map](https://www.openstreetmap.org/node/11912093740) |
| مسجید امام موسی کاظیم(ع) معروف به مسجید بهسودی ها | Afghanistan |  | `osm:n11912093734` | [map](https://www.openstreetmap.org/node/11912093734) |
| مسجید ده روباه | Afghanistan |  | `osm:n11912093736` | [map](https://www.openstreetmap.org/node/11912093736) |
| مسجید قلعه ملیک صفدر | Afghanistan |  | `osm:n11912093739` | [map](https://www.openstreetmap.org/node/11912093739) |
| مسجید ناخیل | Afghanistan |  | `osm:n11912093737` | [map](https://www.openstreetmap.org/node/11912093737) |
| مسجید ولی عصر(عح) معروف به مسجید تارخان | Afghanistan |  | `osm:n11912093735` | [map](https://www.openstreetmap.org/node/11912093735) |
| مسجید گدول | Afghanistan |  | `osm:n11912093738` | [map](https://www.openstreetmap.org/node/11912093738) |
| مصلی و مسجد جامع خاتم الانبیاء(ص) | Herāt, Afghanistan |  | `osm:w1551310555` | [map](https://www.openstreetmap.org/way/1551310555) |
| گلزار شهدا | Afghanistan |  | `osm:w233841025` | [map](https://www.openstreetmap.org/way/233841025) |
| Al-masyidi At-Tauhid | Ciudad Autónoma de Buenos Aires, Argentina |  | `osm:n9472331512` | [map](https://www.openstreetmap.org/node/9472331512) |
| Mezquita Alta Córdoba | Córdoba, Argentina |  | `osm:n4339269971` | [map](https://www.openstreetmap.org/node/4339269971) |
| Blue Mosque | Երևան, Armenia |  | `osm:w235841246` | [map](https://www.openstreetmap.org/way/235841246) |
| Al Zahra Mosque | Sydney, Australia |  | `osm:w548322850` | [map](https://www.openstreetmap.org/way/548322850) |
| Imam Hasan Centre Canberra | Canberra, Australia |  | `osm:n291548764` | [map](https://www.openstreetmap.org/node/291548764) |
| Al-Asr Islamisches Kulturzentrum | Wien, Austria |  | `osm:n13628838150` | [map](https://www.openstreetmap.org/node/13628838150) |
| Hubyar Avrupa Birligi | Wien, Austria |  | `osm:n848530818` | [map](https://www.openstreetmap.org/node/848530818) |
| Islamisches Bildungs- und Kulturzentrum Österreich | Wien, Austria |  | `osm:n2572065646` | [map](https://www.openstreetmap.org/node/2572065646) |
| Hussaini Dalan | Dhaka, Bangladesh |  | `osm:n4715484646` | [map](https://www.openstreetmap.org/node/4715484646) |
| Khorebila South Para Al-Hadis Jama Masjid | Sātkhira, Bangladesh |  | `osm:w1267680675` | [map](https://www.openstreetmap.org/way/1267680675) |
| Roisepur Jama Masjid | Sātkhira, Bangladesh |  | `osm:w619960331` | [map](https://www.openstreetmap.org/way/619960331) |
| Ахль аль-Байт | Minsk, Belarus |  | `osm:w51025221` | [map](https://www.openstreetmap.org/way/51025221) |
| Ar-Riddatou | Brussels, Belgium |  | `osm:n12568884195` | [map](https://www.openstreetmap.org/node/12568884195) |
| Brâhmân | Anderlecht, Belgium |  | `osm:n427877932` | [map](https://www.openstreetmap.org/node/427877932) |
| Mequita de Guarapuava | Guarapuava, Brazil |  | `osm:n11845059827` | [map](https://www.openstreetmap.org/node/11845059827) |
| The biggest mosque | Limbe, Cameroon |  | `osm:w370875938` | [map](https://www.openstreetmap.org/way/370875938) |
| Association Culturelle Islamique de l'Estrie | Sherbrooke, Canada |  | `osm:w360070036` | [map](https://www.openstreetmap.org/way/360070036) |
| Iman Ali (As) Masjid | Gloucester, Canada |  | `osm:w483702355` | [map](https://www.openstreetmap.org/way/483702355) |
| Yaseen Centre of Manitoba | Winnipeg, Canada |  | `osm:w1036047768` | [map](https://www.openstreetmap.org/way/1036047768) |
| al-Hussain Foundation Centre | Markham, Canada |  | `osm:n6685146763` | [map](https://www.openstreetmap.org/node/6685146763) |
| 南开清真寺 | Sanya, China |  | `osm:w1228956187` | [map](https://www.openstreetmap.org/way/1228956187) |
| 清真南寺 | Sanya, China |  | `osm:w780267361` | [map](https://www.openstreetmap.org/way/780267361) |
| Episkopi Mosque | Limassol, Cyprus |  | `osm:w28287623` | [map](https://www.openstreetmap.org/way/28287623) |
| Al Masoomeen Mosque | Kinshasa, Democratic Republic of the Congo |  | `osm:n4225087991` | [map](https://www.openstreetmap.org/node/4225087991) |
| Hussein Mosque | Cairo, Egypt |  | `osm:w24748791` | [map](https://www.openstreetmap.org/way/24748791) |
| Mosquée Assalam | Argenteuil, France |  | `osm:w797698397` | [map](https://www.openstreetmap.org/way/797698397) |
| Mosque | Rustavi, Georgia |  | `osm:n1179614324` | [map](https://www.openstreetmap.org/node/1179614324) |
| Al Hadi e.V. | Chemnitz, Germany |  | `osm:n5405348778` | [map](https://www.openstreetmap.org/node/5405348778) |
| Al Torath e.V. Moschee und Islamisches Kulturzentrum | Berlin, Germany |  | `osm:w135402574` | [map](https://www.openstreetmap.org/way/135402574) |
| Al-Torath e.V. | Berlin, Germany |  | `osm:n5102322080` | [map](https://www.openstreetmap.org/node/5102322080) |
| Alsahraa Versammlung e.V. | Saarlouis, Germany |  | `osm:w354134825` | [map](https://www.openstreetmap.org/way/354134825) |
| Arabisch-Deutscher Kulturverein e.V. | Schwäbisch Gmünd, Germany |  | `osm:w229596468` | [map](https://www.openstreetmap.org/way/229596468) |
| Aserbaidschan Kultur Verein Karlstadt e.V | Karlstadt, Germany |  | `osm:w220777264` | [map](https://www.openstreetmap.org/way/220777264) |
| Deutsch Libanesischer Kulturverein e.V. | Moers, Germany |  | `osm:w322754423` | [map](https://www.openstreetmap.org/way/322754423) |
| Deutsch libanesische Kulturgemeinschaft e.V. | Brietlingen, Germany |  | `osm:n5099915851` | [map](https://www.openstreetmap.org/node/5099915851) |
| Deutsch-libanesische Al-Balagh e.V. | Berlin, Germany |  | `osm:n5102337476` | [map](https://www.openstreetmap.org/node/5102337476) |
| Ehl-i Beyt Moschee | Bergheim, Germany |  | `osm:n8318926698` | [map](https://www.openstreetmap.org/node/8318926698) |
| Ehl-i Beyt Moschee - Schiitische Gemeinde | Köln, Germany |  | `osm:w154324397` | [map](https://www.openstreetmap.org/way/154324397) |
| Gemeinschaft libanesischer Emigranten e. V. | Oldenburg, Germany |  | `osm:w131632893` | [map](https://www.openstreetmap.org/way/131632893) |
| Hazrat Fatima Moschee | Frankfurt am Main, Germany |  | `osm:n1720226797` | [map](https://www.openstreetmap.org/node/1720226797) |
| Imam Husain Verein e.V. | Trier, Germany |  | `osm:n4510245146` | [map](https://www.openstreetmap.org/node/4510245146) |
| Imam-Ali-Moschee | Hamburg, Germany |  | `osm:w37229036` | [map](https://www.openstreetmap.org/way/37229036) |
| Islamische Gemeinschaft Al Batul e.V. | Heide, Germany |  | `osm:w168097810` | [map](https://www.openstreetmap.org/way/168097810) |
| Islamische Gemeinschaft Al-Imam Al-Hussein e.V. | Freiburg im Breisgau, Germany |  | `osm:n4623744558` | [map](https://www.openstreetmap.org/node/4623744558) |
| Islamische Gemeinschaft Alhadi-Kiel e.V | Kiel, Germany |  | `osm:w316097357` | [map](https://www.openstreetmap.org/way/316097357) |
| Islamisches Al-Sahra Center e. V. | Leipzig, Germany |  | `osm:n3278221606` | [map](https://www.openstreetmap.org/node/3278221606) |
| Islamisches Imam Hassan Werk e.V. | Berlin, Germany |  | `osm:n2848134843` | [map](https://www.openstreetmap.org/node/2848134843) |
| Islamisches Kommunikationszentrum Detmold e.V. | Detmold, Germany |  | `osm:w90752102` | [map](https://www.openstreetmap.org/way/90752102) |
| Islamisches Kulturzentrum Köln - Schiitische Gemeinde | Köln, Germany |  | `osm:n1681928821` | [map](https://www.openstreetmap.org/node/1681928821) |
| Kham-i-Sadat e.V. | Tangstedt, Germany |  | `osm:n5124211073` | [map](https://www.openstreetmap.org/node/5124211073) |
| Libanesische Kulturelle Versammlung al-Husain e.V. | Wolfsburg, Germany |  | `osm:n5099903347` | [map](https://www.openstreetmap.org/node/5099903347) |
| Libanesischer Kulturverein Imam al-Husain e.V. | Osnabrück, Germany |  | `osm:w163102107` | [map](https://www.openstreetmap.org/way/163102107) |
| Libanesischer Mutter und Kind Verein e.V. | Wuppertal, Germany |  | `osm:n5583317821` | [map](https://www.openstreetmap.org/node/5583317821) |
| Markaz Rasulallah e.V. | Berlin, Germany |  | `osm:n2478866162` | [map](https://www.openstreetmap.org/node/2478866162) |
| Moschee / Büro für Islamisches Recht - Ayatulah Fadlulah | München, Germany |  | `osm:n2816069084` | [map](https://www.openstreetmap.org/node/2816069084) |
| Salam e.V. | Eggenfelden, Germany |  | `osm:n5102259999` | [map](https://www.openstreetmap.org/node/5102259999) |
| Fyrish NO.1 Masjid | Corentyne berbice, Guyana |  | `osm:w874861485` | [map](https://www.openstreetmap.org/way/874861485) |
| Fyrish NO.2 Masjid | Corentyne berbice, Guyana |  | `osm:n14424114406` | [map](https://www.openstreetmap.org/node/14424114406) |
| Aashoor Khana | Serilingampalle, India |  | `osm:w776400461` | [map](https://www.openstreetmap.org/way/776400461) |
| Ahele-Sunnat-wal-Jamat Masjid | Pune, India |  | `osm:w359957548` | [map](https://www.openstreetmap.org/way/359957548) |
| Asfi Mosque | Lucknow, India |  | `osm:w212500738` | [map](https://www.openstreetmap.org/way/212500738) |
| Astaan Mir Shamsudin Iraqi | Srinagar, India |  | `osm:w680649203` | [map](https://www.openstreetmap.org/way/680649203) |
| Astan Ansari | Srinagar, India |  | `osm:w1463479997` | [map](https://www.openstreetmap.org/way/1463479997) |
| Aza Khana E Zehra | Hyderabad, India |  | `osm:w238284085` | [map](https://www.openstreetmap.org/way/238284085) |
| Dada Hayat Kalandar | Chikmagalūr, India |  | `osm:n1912895026` | [map](https://www.openstreetmap.org/node/1912895026) |
| Hakimi Masjid | Nagpur, India |  | `osm:n9822338084` | [map](https://www.openstreetmap.org/node/9822338084) |
| Imamia Hall | New Delhi, India |  | `osm:w1387122624` | [map](https://www.openstreetmap.org/way/1387122624) |
| Jamia Masjid Muslim Ibn Aqeel | Hanjiwera Payeen, India |  | `osm:n14357979555` | [map](https://www.openstreetmap.org/node/14357979555) |
| Jummah | Nāgercoil, India |  | `osm:w810562996` | [map](https://www.openstreetmap.org/way/810562996) |
| Karbala Diyanat Ud Daula | Lucknow, India |  | `osm:n6875534406` | [map](https://www.openstreetmap.org/node/6875534406) |
| Mahdibagh Masjid | Nagpur, India |  | `osm:n7622938505` | [map](https://www.openstreetmap.org/node/7622938505) |
| Masjid | Burāri, India |  | `osm:w1564688655` | [map](https://www.openstreetmap.org/way/1564688655) |
| Masjid Abu Turab | Srinagar, India |  | `osm:w1462615182` | [map](https://www.openstreetmap.org/way/1462615182) |
| Masjid Imam Zaman | Srinagar, India |  | `osm:n14232873711` | [map](https://www.openstreetmap.org/node/14232873711) |
| Masjid Moula Ali a.s | Srinagar, India |  | `osm:w1531394260` | [map](https://www.openstreetmap.org/way/1531394260) |
| Masjid Sahibe Zaman | Srinagar, India |  | `osm:r20035485` | [map](https://www.openstreetmap.org/relation/20035485) |
| Masjid Zainab | Srinagar, India |  | `osm:w1462842391` | [map](https://www.openstreetmap.org/way/1462842391) |
| Masjid e-Noor | Vasco da Gama, India |  | `osm:w1550629807` | [map](https://www.openstreetmap.org/way/1550629807) |
| Masjid i Askari | Bengaluru, India |  | `osm:w532166920` | [map](https://www.openstreetmap.org/way/532166920) |
| Mazaar Shaheed-E-Salis | Agra, India |  | `osm:w488023839` | [map](https://www.openstreetmap.org/way/488023839) |
| Mosque | Soyībug, India |  | `osm:w41704002` | [map](https://www.openstreetmap.org/way/41704002) |
| Qutbi masjid | Rajkot, India |  | `osm:n14026700463` | [map](https://www.openstreetmap.org/node/14026700463) |
| Raudat Tahera | Mumbai, India |  | `osm:w72571107` | [map](https://www.openstreetmap.org/way/72571107) |
| alawa bibi | Hyderabad, India |  | `osm:n626897221` | [map](https://www.openstreetmap.org/node/626897221) |
| ali masjid | Mumbai, India |  | `osm:w353751244` | [map](https://www.openstreetmap.org/way/353751244) |
| masjid jinabe zainab s.a | Dar Mohalla Bonichakal, India |  | `osm:w1273036315` | [map](https://www.openstreetmap.org/way/1273036315) |
| شیعہ مسجد اور قبرستان رام پور | Rāmpur, India |  | `osm:n9536057231` | [map](https://www.openstreetmap.org/node/9536057231) |
| مسجد فاطمہ زہرا محلہ کلکتہ | Rāmpur, India |  | `osm:n9536057248` | [map](https://www.openstreetmap.org/node/9536057248) |
| Masjid Al Fajri | Surabaya, Indonesia |  | `osm:w123169562` | [map](https://www.openstreetmap.org/way/123169562) |
| Masjid Al-Madaniyah | Kendari, Indonesia |  | `osm:w493223425` | [map](https://www.openstreetmap.org/way/493223425) |
| Mesjid Bagea | Indonesia |  | `osm:w186915029` | [map](https://www.openstreetmap.org/way/186915029) |
| Musholla | Kota Malang, Indonesia |  | `osm:n13670856391` | [map](https://www.openstreetmap.org/node/13670856391) |
| kos | Yogyakarta, Indonesia |  | `osm:n3422668805` | [map](https://www.openstreetmap.org/node/3422668805) |
| Maqam al-Nabi Hussein | אשקלון, Israel |  | `osm:w789111281` | [map](https://www.openstreetmap.org/way/789111281) |
| Mosquée Moussa Diabaté | Bouaké, Ivory Coast |  | `osm:n5540846170` | [map](https://www.openstreetmap.org/node/5540846170) |
| مسجد حذيفة بن اليمان | Irbid, Jordan |  | `osm:n7505065893` | [map](https://www.openstreetmap.org/node/7505065893) |
| Кладбище | Kazakhstan |  | `osm:w277743640` | [map](https://www.openstreetmap.org/way/277743640) |
| Мечеть | Kazakhstan |  | `osm:w795607426` | [map](https://www.openstreetmap.org/way/795607426) |
| Keringet Mosque | Kitale, Kenya |  | `osm:n6908909076` | [map](https://www.openstreetmap.org/node/6908909076) |
| Khoja Mosque | Nairobi, Kenya |  | `osm:w125107762` | [map](https://www.openstreetmap.org/way/125107762) |
| Lakole Mosque | Kenya |  | `osm:n3695322669` | [map](https://www.openstreetmap.org/node/3695322669) |
| Marigat Mosque | Kenya |  | `osm:n6807332155` | [map](https://www.openstreetmap.org/node/6807332155) |
| Mugungu Limbo | Kenya |  | `osm:w795296544` | [map](https://www.openstreetmap.org/way/795296544) |
| Abdulsamad Abdullah Marafi Mosque | سلوى, Kuwait |  | `osm:w461247385` | [map](https://www.openstreetmap.org/way/461247385) |
| Al Baharna Old mosque | Kuwait City, Kuwait |  | `osm:w733337076` | [map](https://www.openstreetmap.org/way/733337076) |
| Al Mazidi | Kuwait City, Kuwait |  | `osm:w154718559` | [map](https://www.openstreetmap.org/way/154718559) |
| Al Mughisel | Kuwait City, Kuwait |  | `osm:w1146642299` | [map](https://www.openstreetmap.org/way/1146642299) |
| Al Sahaf | Kuwait City, Kuwait |  | `osm:w154718636` | [map](https://www.openstreetmap.org/way/154718636) |
| Al Sayid Abdullah Al Aealam | Kuwait City, Kuwait |  | `osm:w154718605` | [map](https://www.openstreetmap.org/way/154718605) |
| Al Wazzan Mosque | Kuwait City, Kuwait |  | `osm:w347821520` | [map](https://www.openstreetmap.org/way/347821520) |
| Al-Imam Al-Hasan Mosque | بيان - قطعة 12, Kuwait |  | `osm:w456485747` | [map](https://www.openstreetmap.org/way/456485747) |
| Al-Naqi Mosque | الدسمة - قطعة 4, Kuwait |  | `osm:w454961696` | [map](https://www.openstreetmap.org/way/454961696) |
| Amar Mosque | Ḩawallī, Kuwait |  | `osm:w454982412` | [map](https://www.openstreetmap.org/way/454982412) |
| Baharna Mosque | Ḩawallī, Kuwait |  | `osm:w456378500` | [map](https://www.openstreetmap.org/way/456378500) |
| Fatima Al Zahraa Mosque | Kuwait City, Kuwait |  | `osm:w452745147` | [map](https://www.openstreetmap.org/way/452745147) |
| Imam Sadiq | Kuwait City, Kuwait |  | `osm:w1147631403` | [map](https://www.openstreetmap.org/way/1147631403) |
| Khadija Bint Khuwaylid Mosque | شمال غرب الصليبخات - قطعة 1, Kuwait |  | `osm:w1308766114` | [map](https://www.openstreetmap.org/way/1308766114) |
| Maqamis Mosque | الرميثية, Kuwait |  | `osm:w363850915` | [map](https://www.openstreetmap.org/way/363850915) |
| Murad Behbahani | Kuwait City, Kuwait |  | `osm:w452590501` | [map](https://www.openstreetmap.org/way/452590501) |
| Shaaban Mosque | Kuwait City, Kuwait |  | `osm:w308547558` | [map](https://www.openstreetmap.org/way/308547558) |
| Sheereen Mosque | Kuwait City, Kuwait |  | `osm:w433717326` | [map](https://www.openstreetmap.org/way/433717326) |
| أبو الفضل العباس بن علي بن أبي طالب | Şabāḩ as Sālim, Kuwait |  | `osm:w1152581900` | [map](https://www.openstreetmap.org/way/1152581900) |
| أحمد الصراف (جعفري) | Kuwait |  | `osm:w1148432009` | [map](https://www.openstreetmap.org/way/1148432009) |
| الإمام الباقر | Şabāḩ as Sālim, Kuwait |  | `osm:w1152608569` | [map](https://www.openstreetmap.org/way/1152608569) |
| الإمام الحسين | Ḩawallī, Kuwait |  | `osm:w1152644891` | [map](https://www.openstreetmap.org/way/1152644891) |
| الرسول الأكرم | Kuwait City, Kuwait |  | `osm:w1134202496` | [map](https://www.openstreetmap.org/way/1134202496) |
| العترة الطاهرة (جعفري) | Al Aḩmadī, Kuwait |  | `osm:w235205046` | [map](https://www.openstreetmap.org/way/235205046) |
| جعفر بن أبي طالب (جعفري) | Kuwait City, Kuwait |  | `osm:w1147526820` | [map](https://www.openstreetmap.org/way/1147526820) |
| سيد حسن الزلزلة | Şabāḩ as Sālim, Kuwait |  | `osm:w1152313401` | [map](https://www.openstreetmap.org/way/1152313401) |
| شعبان (جعفري) | Ḩawallī, Kuwait |  | `osm:w1152639288` | [map](https://www.openstreetmap.org/way/1152639288) |
| عباس ميرزا حسين (جعفري) | Kuwait City, Kuwait |  | `osm:w378059972` | [map](https://www.openstreetmap.org/way/378059972) |
| عبد الوهاب الوزان | Şabāḩ as Sālim, Kuwait |  | `osm:w1152894222` | [map](https://www.openstreetmap.org/way/1152894222) |
| محمد بن أبي بكر | Kuwait City, Kuwait |  | `osm:w1133839042` | [map](https://www.openstreetmap.org/way/1133839042) |
| مسجد المهدي | الرقعي, Kuwait |  | `osm:w1150552460` | [map](https://www.openstreetmap.org/way/1150552460) |
| مسجد فاطمة الزهراء | عبدالله المبارك, Kuwait |  | `osm:w1150541983` | [map](https://www.openstreetmap.org/way/1150541983) |
| Khoja | Antananarivo, Madagascar |  | `osm:w76701295` | [map](https://www.openstreetmap.org/way/76701295) |
| Surau | Setapak, Malaysia |  | `osm:w773571754` | [map](https://www.openstreetmap.org/way/773571754) |
| Mosquée Djinguereber | Mali |  | `osm:r6859531` | [map](https://www.openstreetmap.org/relation/6859531) |
| Mosquée Koko | Mali |  | `osm:n6276871404` | [map](https://www.openstreetmap.org/node/6276871404) |
| Mosquée Moribougou | Mali |  | `osm:n6276871405` | [map](https://www.openstreetmap.org/node/6276871405) |
| Mosquée Sarana | Mali |  | `osm:n6276533168` | [map](https://www.openstreetmap.org/node/6276533168) |
| Mosquée de Sankoré | Mali |  | `osm:r7500203` | [map](https://www.openstreetmap.org/relation/7500203) |
| Petite mosquée de Sankoré | Mali |  | `osm:w517912260` | [map](https://www.openstreetmap.org/way/517912260) |
| Sidi Yahya Mosque | Mali |  | `osm:w308864956` | [map](https://www.openstreetmap.org/way/308864956) |
| Cimetière de Kahani | Mamoudzou, Mayotte |  | `osm:w974038099` | [map](https://www.openstreetmap.org/way/974038099) |
| Mosqué de Niambo | Mamoudzou, Mayotte |  | `osm:w973108033` | [map](https://www.openstreetmap.org/way/973108033) |
| Mezquita Suriyah | Torreón, Mexico |  | `osm:w756122764` | [map](https://www.openstreetmap.org/way/756122764) |
| Masjid Ali | Nampula, Mozambique |  | `osm:n3428420179` | [map](https://www.openstreetmap.org/node/3428420179) |
| Peacok Mension | Mandalay, Myanmar |  | `osm:w257879124` | [map](https://www.openstreetmap.org/way/257879124) |
| ဇီးကုန်းဗလီ | ဇီးကုန်း, Myanmar |  | `osm:n12079570411` | [map](https://www.openstreetmap.org/node/12079570411) |
| Mosquée Moussa Souleymane | Niamey, Niger |  | `osm:n3191292121` | [map](https://www.openstreetmap.org/node/3191292121) |
| A'Ssalam Mosque | Muscat, Oman |  | `osm:w1381949497` | [map](https://www.openstreetmap.org/way/1381949497) |
| Masjid Rasool Al Azam | Muscat, Oman |  | `osm:w284769671` | [map](https://www.openstreetmap.org/way/284769671) |
| جامع أهل البيت عليهم السلام | As Suwayq, Oman |  | `osm:n13651969223` | [map](https://www.openstreetmap.org/node/13651969223) |
| جامع الرسول الاعظم | Seeb, Oman |  | `osm:w284160061` | [map](https://www.openstreetmap.org/way/284160061) |
| Alaam Wala Ghar | Karachi, Pakistan |  | `osm:n12139517397` | [map](https://www.openstreetmap.org/node/12139517397) |
| Aman Bargah Mosque | اسلام آباد, Pakistan |  | `osm:w469549700` | [map](https://www.openstreetmap.org/way/469549700) |
| Baab ul Islam | Karachi, Pakistan |  | `osm:n5236270362` | [map](https://www.openstreetmap.org/node/5236270362) |
| Bab ul Ilm | Karachi, Pakistan |  | `osm:w432347121` | [map](https://www.openstreetmap.org/way/432347121) |
| Bab ul ilm Masjid | Islamabad, Pakistan |  | `osm:w460564931` | [map](https://www.openstreetmap.org/way/460564931) |
| Dar e Abbas Khadizai | Kohat, Pakistan |  | `osm:n10251403104` | [map](https://www.openstreetmap.org/node/10251403104) |
| Dargah Syed Shah Hassan Sarkar Bukhari | Pakistan |  | `osm:w1337616499` | [map](https://www.openstreetmap.org/way/1337616499) |
| Dera Syed Saleem Raza Shah | پیرمحل, Pakistan |  | `osm:n13112692478` | [map](https://www.openstreetmap.org/node/13112692478) |
| Doya Syed Musharaf Hussain | Khadizai, Pakistan |  | `osm:n10251403103` | [map](https://www.openstreetmap.org/node/10251403103) |
| Eid Gah Khadda | Karachi, Pakistan |  | `osm:w682047049` | [map](https://www.openstreetmap.org/way/682047049) |
| Eidgah | Karachi, Pakistan |  | `osm:w681766641` | [map](https://www.openstreetmap.org/way/681766641) |
| Gulbahar Eidgah | Karachi, Pakistan |  | `osm:w880818364` | [map](https://www.openstreetmap.org/way/880818364) |
| Gultari Community Hall | Skardu, Pakistan |  | `osm:n6349331856` | [map](https://www.openstreetmap.org/node/6349331856) |
| Hazara | Karachi, Pakistan |  | `osm:w721101869` | [map](https://www.openstreetmap.org/way/721101869) |
| Imam Muhammad Baqir Mosque | اسلام آباد, Pakistan |  | `osm:w629487607` | [map](https://www.openstreetmap.org/way/629487607) |
| Imamia Jamia Masjid Gilgit | گلگت, Pakistan |  | `osm:w397190035` | [map](https://www.openstreetmap.org/way/397190035) |
| Imamia Masjid | گجرات, Pakistan |  | `osm:n7577197596` | [map](https://www.openstreetmap.org/node/7577197596) |
| Iranian Hussainia | Karachi, Pakistan |  | `osm:w682306643` | [map](https://www.openstreetmap.org/way/682306643) |
| Jafria | Sahiwal, Pakistan |  | `osm:n12926840177` | [map](https://www.openstreetmap.org/node/12926840177) |
| Jama e Masjid | سکردو, Pakistan |  | `osm:w677660311` | [map](https://www.openstreetmap.org/way/677660311) |
| Jamia Masjid | Pakistan |  | `osm:n6640566305` | [map](https://www.openstreetmap.org/node/6640566305) |
| Jamia Masjid Ali Ul Murtaza | Pasrur, Pakistan |  | `osm:w1565433982` | [map](https://www.openstreetmap.org/way/1565433982) |
| Jamia Masjid Ummul Baneen Gulshan-i-Shumaal | Rawalpindi, Pakistan |  | `osm:n12002711947` | [map](https://www.openstreetmap.org/node/12002711947) |
| Jamia Msajid Muhammadia | موضع اکبر, Pakistan |  | `osm:w548167468` | [map](https://www.openstreetmap.org/way/548167468) |
| Jamia Tul Murtaza | اسلام آباد, Pakistan |  | `osm:n313218652` | [map](https://www.openstreetmap.org/node/313218652) |
| Khawajgan Narowali | Lahore, Pakistan |  | `osm:w1027568123` | [map](https://www.openstreetmap.org/way/1027568123) |
| Kherchum JK | Pakistan |  | `osm:w648363027` | [map](https://www.openstreetmap.org/way/648363027) |
| Khoja | Karachi, Pakistan |  | `osm:w694603829` | [map](https://www.openstreetmap.org/way/694603829) |
| Madaklasht JK.2 | Pakistan |  | `osm:w992737349` | [map](https://www.openstreetmap.org/way/992737349) |
| Masjid | Chak No 119/7-DR, Pakistan |  | `osm:n12549702522` | [map](https://www.openstreetmap.org/node/12549702522) |
| Masjid | Gilgit, Pakistan |  | `osm:n10931472446` | [map](https://www.openstreetmap.org/node/10931472446) |
| Masjid Al Abbas | Gilgit, Pakistan |  | `osm:n9657959350` | [map](https://www.openstreetmap.org/node/9657959350) |
| Masjid E Shuhda | Sukkur, Pakistan |  | `osm:n5336482463` | [map](https://www.openstreetmap.org/node/5336482463) |
| Masjid Hussan Askari | Skardu, Pakistan |  | `osm:w677386221` | [map](https://www.openstreetmap.org/way/677386221) |
| Masjid Imam Hussein | Rawalpindi, Pakistan |  | `osm:w1146093893` | [map](https://www.openstreetmap.org/way/1146093893) |
| Masjid e Jaffria | Gilgit, Pakistan |  | `osm:n9690344390` | [map](https://www.openstreetmap.org/node/9690344390) |
| Mazar Shah Qambar-e Aftob | Pakistan |  | `osm:n5171527248` | [map](https://www.openstreetmap.org/node/5171527248) |
| Mehfil-e-Jaffaria | Karachi, Pakistan |  | `osm:w694376357` | [map](https://www.openstreetmap.org/way/694376357) |
| Minhaj ul Hussain Mosque | Lahore, Pakistan |  | `osm:n5273680543` | [map](https://www.openstreetmap.org/node/5273680543) |
| Noorani Eid Gah | Karachi, Pakistan |  | `osm:w899397544` | [map](https://www.openstreetmap.org/way/899397544) |
| Qasr-e-Abu Talib | Gujrat, Pakistan |  | `osm:w1217232347` | [map](https://www.openstreetmap.org/way/1217232347) |
| Qatalgah Mosque | Skardu, Pakistan |  | `osm:w1160590579` | [map](https://www.openstreetmap.org/way/1160590579) |
| Sector G Mosque | Model Town, Pakistan |  | `osm:w1570619423` | [map](https://www.openstreetmap.org/way/1570619423) |
| Shaheed Ali Murtaza Shad Masjid | Skardu, Pakistan |  | `osm:w401409713` | [map](https://www.openstreetmap.org/way/401409713) |
| Shengus Madrassa | Pakistan |  | `osm:w969586391` | [map](https://www.openstreetmap.org/way/969586391) |
| Shengus Mosque | Pakistan |  | `osm:w969586412` | [map](https://www.openstreetmap.org/way/969586412) |
| Shrine of Alif Shah | Rawalpindi, Pakistan |  | `osm:n7805801623` | [map](https://www.openstreetmap.org/node/7805801623) |
| Shrine of Ayatullah Sheikh Ali Najafi | برولمو, Pakistan |  | `osm:w1583351085` | [map](https://www.openstreetmap.org/way/1583351085) |
| Sibtain Madarsa | Karachi, Pakistan |  | `osm:w801390373` | [map](https://www.openstreetmap.org/way/801390373) |
| شیعاں کشمیریاں | Lahore, Pakistan |  | `osm:w618632042` | [map](https://www.openstreetmap.org/way/618632042) |
| عید گاہ | Sialkot, Pakistan |  | `osm:n8878100804` | [map](https://www.openstreetmap.org/node/8878100804) |
| Al-Rahma Mosque | عبسان الكبيرة, Palestinian Territory |  | `osm:w41316524` | [map](https://www.openstreetmap.org/way/41316524) |
| Al-masjad Alkabeer | Nablus, Palestinian Territory |  | `osm:n431794888` | [map](https://www.openstreetmap.org/node/431794888) |
| Hussin Amin Worship Center | Jolo, Sulu, Philippines |  | `osm:n3709934415` | [map](https://www.openstreetmap.org/node/3709934415) |
| Ильмулаим | Russia |  | `osm:w1536622687` | [map](https://www.openstreetmap.org/way/1536622687) |
| Мечеть | Прииртышский, Russia |  | `osm:w533627032` | [map](https://www.openstreetmap.org/way/533627032) |
| Мечеть Кул-Шариф | Урай, Russia |  | `osm:w523935034` | [map](https://www.openstreetmap.org/way/523935034) |
| Мечеть имени Имама Саджада | Мискинджа, Russia |  | `osm:w768383583` | [map](https://www.openstreetmap.org/way/768383583) |
| Соборная мечеть | Tobolsk, Russia |  | `osm:w431135308` | [map](https://www.openstreetmap.org/way/431135308) |
| Срар КАЛ | Russia |  | `osm:w767657265` | [map](https://www.openstreetmap.org/way/767657265) |
| Хатам Аль-Анбия | Cherëmushki, Russia |  | `osm:w40008925` | [map](https://www.openstreetmap.org/way/40008925) |
| Шиитская Мечеть | Астрахань, Russia |  | `osm:w116587155` | [map](https://www.openstreetmap.org/way/116587155) |
| Шиитская мечеть "Инам" | Mytishchi, Russia |  | `osm:n11274235440` | [map](https://www.openstreetmap.org/node/11274235440) |
| Шимед срар | Russia |  | `osm:w767657266` | [map](https://www.openstreetmap.org/way/767657266) |
| мечеть | Derbent, Russia |  | `osm:w778568312` | [map](https://www.openstreetmap.org/way/778568312) |
| Al Khidr Mosque | Dammam, Saudi Arabia |  | `osm:w204684367` | [map](https://www.openstreetmap.org/way/204684367) |
| Al-Hadi Mosque | Saudi Arabia |  | `osm:w353243935` | [map](https://www.openstreetmap.org/way/353243935) |
| Al-Hamzah Mosque | Dammam, Saudi Arabia |  | `osm:w549249776` | [map](https://www.openstreetmap.org/way/549249776) |
| Alfath Mosque | Dammam, Saudi Arabia |  | `osm:w205103343` | [map](https://www.openstreetmap.org/way/205103343) |
| Alhasan Bin Ali Mosque | Dammam, Saudi Arabia |  | `osm:w549248829` | [map](https://www.openstreetmap.org/way/549248829) |
| Arrasool Alazam Mosque | Dammam, Saudi Arabia |  | `osm:w229636009` | [map](https://www.openstreetmap.org/way/229636009) |
| Imam Al-Baqir (AS) Mosque | Dammam, Saudi Arabia |  | `osm:w549249777` | [map](https://www.openstreetmap.org/way/549249777) |
| Imam Hassan Mosque | Dammam, Saudi Arabia |  | `osm:w204675743` | [map](https://www.openstreetmap.org/way/204675743) |
| Imam Zain Al-Abideen Mosque | Dammam, Saudi Arabia |  | `osm:w549249778` | [map](https://www.openstreetmap.org/way/549249778) |
| The Prophet Mosque | Dammam, Saudi Arabia |  | `osm:w549249775` | [map](https://www.openstreetmap.org/way/549249775) |
| sheikh fayez mosque in Tarout | Dammam, Saudi Arabia |  | `osm:w204680944` | [map](https://www.openstreetmap.org/way/204680944) |
| المسجد الرسول الأعظم صلى الله عليه وآله - الجامع | Al Mubarraz, Saudi Arabia |  | `osm:n1279089810` | [map](https://www.openstreetmap.org/node/1279089810) |
| جامع الإمام الحسن (ع) | Al Mubarraz, Saudi Arabia |  | `osm:n4275831389` | [map](https://www.openstreetmap.org/node/4275831389) |
| جامع الإمام الحسين بن علي بن أبي طالب رضي الله عنه | Dammam, Saudi Arabia |  | `osm:w1242991978` | [map](https://www.openstreetmap.org/way/1242991978) |
| جامع الإمام الهادي (ع) | Al Mubarraz, Saudi Arabia |  | `osm:w1294933670` | [map](https://www.openstreetmap.org/way/1294933670) |
| مسجد أهل البيت عليهم السلام | الثريا, Saudi Arabia |  | `osm:w406548900` | [map](https://www.openstreetmap.org/way/406548900) |
| مسجد الإمام الصادق عليه السلام | Al Mubarraz, Saudi Arabia |  | `osm:n1279089805` | [map](https://www.openstreetmap.org/node/1279089805) |
| مسجد الإمام علي (ع) | Al Mubarraz, Saudi Arabia |  | `osm:w1294933669` | [map](https://www.openstreetmap.org/way/1294933669) |
| مسجد الإمام علي عليه السلام | Al Mubarraz, Saudi Arabia |  | `osm:n1279089790` | [map](https://www.openstreetmap.org/node/1279089790) |
| مسجد الرسول الأعظم | Al Mubarraz, Saudi Arabia |  | `osm:n4398825593` | [map](https://www.openstreetmap.org/node/4398825593) |
| مسجد الرسول الأعظم (ص) | Al Mubarraz, Saudi Arabia |  | `osm:n4424583795` | [map](https://www.openstreetmap.org/node/4424583795) |
| مسجد الشيخ محمّد الكبير آل أبي خمسين | الهفوف, Saudi Arabia |  | `osm:n3378420692` | [map](https://www.openstreetmap.org/node/3378420692) |
| مسجد المحروس | Dammam, Saudi Arabia |  | `osm:w645961846` | [map](https://www.openstreetmap.org/way/645961846) |
| Mesquita Alí | Barcelona, Spain |  | `osm:n5108932664` | [map](https://www.openstreetmap.org/node/5108932664) |
| Masjid As-Sayyida Khawla | بعلبك, Syria |  | `osm:w301456861` | [map](https://www.openstreetmap.org/way/301456861) |
| Sayyidah Zaynab Shrine | Damascus, Syria |  | `osm:n12989783743` | [map](https://www.openstreetmap.org/node/12989783743) |
| المسجد الأموي | الفوعة, Syria |  | `osm:w569157026` | [map](https://www.openstreetmap.org/way/569157026) |
| جامع أبو حفص | الفوعة, Syria |  | `osm:w569157025` | [map](https://www.openstreetmap.org/way/569157025) |
| جامع القرية | Homs, Syria |  | `osm:n12407284688` | [map](https://www.openstreetmap.org/node/12407284688) |
| جامع سيدي مدرك الفزاري Sidi Madrak Al-Fazari Mosque | السيدة زينب, Syria |  | `osm:n339756344` | [map](https://www.openstreetmap.org/node/339756344) |
| مسجد الإمام الحسن عليه السلام | النبي شيث, Syria |  | `osm:w583751933` | [map](https://www.openstreetmap.org/way/583751933) |
| مسجد الخضر | دورس, Syria |  | `osm:w617684680` | [map](https://www.openstreetmap.org/way/617684680) |
| مسجد النبي شيث | النبي شيث, Syria |  | `osm:w97827347` | [map](https://www.openstreetmap.org/way/97827347) |
| مسجد النقطة | Aleppo, Syria |  | `osm:n3713918182` | [map](https://www.openstreetmap.org/node/3713918182) |
| ITREB | Tajikistan |  | `osm:w173372238` | [map](https://www.openstreetmap.org/way/173372238) |
| Al Madrasat Jabaliswafa | Dar es salaam, Tanzania |  | `osm:n5358932067` | [map](https://www.openstreetmap.org/node/5358932067) |
| Al Masjid Hamimu | Dar es salaam, Tanzania |  | `osm:n5201575146` | [map](https://www.openstreetmap.org/node/5201575146) |
| Almadrasatu Ssalaamatu l-Islaamiyyat mosque | Dar es salaam, Tanzania |  | `osm:w366882775` | [map](https://www.openstreetmap.org/way/366882775) |
| Madrasat Hidayaati | Dar es salaam, Tanzania |  | `osm:n5422315183` | [map](https://www.openstreetmap.org/node/5422315183) |
| Masjid Akram | Dar es salaaam, Tanzania |  | `osm:n5342893687` | [map](https://www.openstreetmap.org/node/5342893687) |
| Masjid Noor | Mwanza, Tanzania |  | `osm:n8532227315` | [map](https://www.openstreetmap.org/node/8532227315) |
| Masjid Nuur | Tanzania |  | `osm:w365729776` | [map](https://www.openstreetmap.org/way/365729776) |
| Masjid Rahman | Dar es Salaam, Tanzania |  | `osm:n9267205941` | [map](https://www.openstreetmap.org/node/9267205941) |
| Masjud Shadhully | Dar es Salaam, Tanzania |  | `osm:n9267203400` | [map](https://www.openstreetmap.org/node/9267203400) |
| Mosque | Dar es salaam, Tanzania |  | `osm:n5492945477` | [map](https://www.openstreetmap.org/node/5492945477) |
| Msikiti wa Ngamia | Dar es Salaam, Tanzania |  | `osm:w461118658` | [map](https://www.openstreetmap.org/way/461118658) |
| Mu-Umina | Dar es salaaam, Tanzania |  | `osm:w341421893` | [map](https://www.openstreetmap.org/way/341421893) |
| Mulzah Wilmar | Dar es salaam, Tanzania |  | `osm:n6354480701` | [map](https://www.openstreetmap.org/node/6354480701) |
| Tungi Friday Mosque | Dar es salaam, Tanzania |  | `osm:w380544697` | [map](https://www.openstreetmap.org/way/380544697) |
| kwa mzee hafidhy | Tanzania |  | `osm:n6480401683` | [map](https://www.openstreetmap.org/node/6480401683) |
| Al-Kawthar Cultural Foundation | The Hague, The Netherlands |  | `osm:n5910055485` | [map](https://www.openstreetmap.org/node/5910055485) |
| ISN Deventer Centrum Moskee | Apeldoorn, The Netherlands |  | `osm:w262354034` | [map](https://www.openstreetmap.org/way/262354034) |
| Alulbeyt Yayıncılık | İstanbul, Turkey |  | `osm:n5105040536` | [map](https://www.openstreetmap.org/node/5105040536) |
| Hazreti Hızır Türbesi | Hatay, Turkey |  | `osm:w332546939` | [map](https://www.openstreetmap.org/way/332546939) |
| Çavuş Köyü Mezarlığı | Turkey |  | `osm:w1491089016` | [map](https://www.openstreetmap.org/way/1491089016) |
| Imam Reza Metjidi | Ashgabat, Turkmenistan |  | `osm:w570668127` | [map](https://www.openstreetmap.org/way/570668127) |
| Iranian Mosque | Ashgabat, Turkmenistan |  | `osm:w476304439` | [map](https://www.openstreetmap.org/way/476304439) |
| Jinja Mosque | Njeru, Uganda |  | `osm:w302835462` | [map](https://www.openstreetmap.org/way/302835462) |
| MUBS Mosque | Kampala, Uganda |  | `osm:n3153310193` | [map](https://www.openstreetmap.org/node/3153310193) |
| Азербайджанська мечеть | Kharkiv, Ukraine |  | `osm:w86458551` | [map](https://www.openstreetmap.org/way/86458551) |
| Al Zahra Mosque | Sharjah, United Arab Emirates |  | `osm:w259112017` | [map](https://www.openstreetmap.org/way/259112017) |
| Al Zahra Mosque | Sharjah, United Arab Emirates |  | `osm:w463189176` | [map](https://www.openstreetmap.org/way/463189176) |
| Ali ibn Abi Talib Iranian Mosque | دبي, United Arab Emirates |  | `osm:w260895319` | [map](https://www.openstreetmap.org/way/260895319) |
| Boumousi Grand Mosque | United Arab Emirates |  | `osm:w198532307` | [map](https://www.openstreetmap.org/way/198532307) |
| Khadri Masjid | Warīsān, United Arab Emirates |  | `osm:w259056411` | [map](https://www.openstreetmap.org/way/259056411) |
| Masjid Khadija Al Kubra | Dubai, United Arab Emirates |  | `osm:w351247151` | [map](https://www.openstreetmap.org/way/351247151) |
| المسجد الإيراني | Warīsān, United Arab Emirates |  | `osm:n5126399564` | [map](https://www.openstreetmap.org/node/5126399564) |
| مسجد الإمام الحسين الإيراني | Warīsān, United Arab Emirates |  | `osm:w438372910` | [map](https://www.openstreetmap.org/way/438372910) |
| مسجد جامع | United Arab Emirates |  | `osm:n3016514870` | [map](https://www.openstreetmap.org/node/3016514870) |
| نمازخانه | United Arab Emirates |  | `osm:n4592807992` | [map](https://www.openstreetmap.org/node/4592807992) |
| Al Murtaza Trust | Manchester, United Kingdom |  | `osm:n9892528809` | [map](https://www.openstreetmap.org/node/9892528809) |
| Al Raza Foundation | Manchester, United Kingdom |  | `osm:w1157492860` | [map](https://www.openstreetmap.org/way/1157492860) |
| Al-Masjid al-Nur | Stockport, United Kingdom |  | `osm:w1157492354` | [map](https://www.openstreetmap.org/way/1157492354) |
| Bagh E Zehra | Woking, United Kingdom |  | `osm:n348287515` | [map](https://www.openstreetmap.org/node/348287515) |
| Dar Al-Islam Foundation | Manchester, United Kingdom |  | `osm:n11910523029` | [map](https://www.openstreetmap.org/node/11910523029) |
| Husaini Islamic Centre | Peterborough, United Kingdom |  | `osm:r21157967` | [map](https://www.openstreetmap.org/relation/21157967) |
| Husseini Islamic Mission | Isleworth, United Kingdom |  | `osm:w818250610` | [map](https://www.openstreetmap.org/way/818250610) |
| Imamia Mission | Ilford, United Kingdom |  | `osm:w1022553897` | [map](https://www.openstreetmap.org/way/1022553897) |
| Masjid-Al-Husayn Mosque | Leicester, United Kingdom |  | `osm:w564076403` | [map](https://www.openstreetmap.org/way/564076403) |
| Sakina Trust Centre | Walthamstow, United Kingdom |  | `osm:w198717337` | [map](https://www.openstreetmap.org/way/198717337) |
| Anjuman-e-Najmi | Detroit, United States |  | `osm:w318519031` | [map](https://www.openstreetmap.org/way/318519031) |
| Mountain House Musalla | Mountain House, United States |  | `osm:n14013632056` | [map](https://www.openstreetmap.org/node/14013632056) |
| Nebraska Islamic Foundation | Lincoln, United States |  | `osm:r19443784` | [map](https://www.openstreetmap.org/relation/19443784) |
| Cathedral Mosque of KHIYOBON | Bukhara, Uzbekistan |  | `osm:n5292150293` | [map](https://www.openstreetmap.org/node/5292150293) |
| Cathedral mosque Zirabad | Bukhara, Uzbekistan |  | `osm:n7483195490` | [map](https://www.openstreetmap.org/node/7483195490) |
| Murad Avliya Mausoleum | Samarkand, Uzbekistan |  | `osm:w614035210` | [map](https://www.openstreetmap.org/way/614035210) |
| Murod Avliyo masjidi | Samarkand, Uzbekistan |  | `osm:n7139515275` | [map](https://www.openstreetmap.org/node/7139515275) |
| Panjab Madrassah | Samarkand, Uzbekistan |  | `osm:w615442470` | [map](https://www.openstreetmap.org/way/615442470) |
| Panjab Mosque | Samarkand, Uzbekistan |  | `osm:w615442024` | [map](https://www.openstreetmap.org/way/615442024) |
| Xo'ja Mirali masjidi | Bukhara, Uzbekistan |  | `osm:n7139367597` | [map](https://www.openstreetmap.org/node/7139367597) |
| Al-Salam Mosque | عمران, Yemen |  | `osm:n3048463321` | [map](https://www.openstreetmap.org/node/3048463321) |
| Hijab Mosque | Yemen |  | `osm:w1271196184` | [map](https://www.openstreetmap.org/way/1271196184) |
| The Great Mosque of Amran | عمران, Yemen |  | `osm:w482465164` | [map](https://www.openstreetmap.org/way/482465164) |

## To confirm

Tagged Muslim, with a name that may be Shia. Many are Sunni. Listed only once `decisions.tsv` says yes.

| Name | City | Website | Key | |
| --- | --- | --- | --- | --- |
| Albatool Fatima Association | Nepean, Canada |  | `osm:w233908909` | [map](https://www.openstreetmap.org/way/233908909) |
| Fatima-Zohra | Montréal, Canada |  | `osm:n509331412` | [map](https://www.openstreetmap.org/node/509331412) |
| Fraser Valley Jamatkhanna | Surrey, Canada | https://fraser-valley.edan.io/ | `osm:w550368196` | [map](https://www.openstreetmap.org/way/550368196) |
| Imdadul Islamic Jamat | Toronto, Canada |  | `osm:w66979961` | [map](https://www.openstreetmap.org/way/66979961) |
| Masjid Al Fatima | Edmonton, Canada |  | `osm:w553399096` | [map](https://www.openstreetmap.org/way/553399096) |
| Alif Centre - Jamaat-e-Islami Mosque | India |  | `osm:n11952449642` | [map](https://www.openstreetmap.org/node/11952449642) |
| Athar Jamaath Masjid | Coimbatore, India |  | `osm:n9567217471` | [map](https://www.openstreetmap.org/node/9567217471) |
| Azhoor Muslim Jamath Mosque | Thiruvananthapuram, India |  | `osm:n7519042183` | [map](https://www.openstreetmap.org/node/7519042183) |
| Chaliyath Muslim Jamath | Kollam, India |  | `osm:w803072797` | [map](https://www.openstreetmap.org/way/803072797) |
| Dargah Hazrath Syed Shah Hussaini Peer Hussaini Chishti Al-quadri Al-qumesi | Rāichūr, India |  | `osm:n8196833387` | [map](https://www.openstreetmap.org/node/8196833387) |
| Dargah Hussain Shah Wali | Kukatpally, India |  | `osm:n4472294393` | [map](https://www.openstreetmap.org/node/4472294393) |
| Dargah-e-Sharif Hazrath Sultan Shahwar Ali Shah Hussaini Khadari Sarwari | Yelahanka, India |  | `osm:w1383295697` | [map](https://www.openstreetmap.org/way/1383295697) |
| Elippakulam Muslim Jamath | India |  | `osm:w803471456` | [map](https://www.openstreetmap.org/way/803471456) |
| Fatima Masjid | Rāichūr, India |  | `osm:n8196833464` | [map](https://www.openstreetmap.org/node/8196833464) |
| Fatima Masjid | India |  | `osm:n8196833547` | [map](https://www.openstreetmap.org/node/8196833547) |
| Fatima Masjid | Belagavi, India |  | `osm:n8196833751` | [map](https://www.openstreetmap.org/node/8196833751) |
| Fatima Masjid | Chitradurga, India |  | `osm:n8196835187` | [map](https://www.openstreetmap.org/node/8196835187) |
| Ghulam Hussain Mosque | Chennai, India |  | `osm:w1552534774` | [map](https://www.openstreetmap.org/way/1552534774) |
| HAZRAT JORAVER PEER DARGAH [VAZAHAT HUSSAIN BAWA SAHEB] | vadodara, India |  | `osm:n9073664372` | [map](https://www.openstreetmap.org/node/9073664372) |
| Hazrat Nizamuddin Hussain Shah Bagdadi Rahmatullah Alaih Mosque | Mumbai, India |  | `osm:w251508381` | [map](https://www.openstreetmap.org/way/251508381) |
| Hazrat Syed Khwaja Wali Ullah Hussaini Rahmatullah dargah | Bidar, India |  | `osm:n12636049825` | [map](https://www.openstreetmap.org/node/12636049825) |
| Husaini Masjid | Hubballi, India |  | `osm:n8196834058` | [map](https://www.openstreetmap.org/node/8196834058) |
| Hussain | Khammam, India |  | `osm:n945994442` | [map](https://www.openstreetmap.org/node/945994442) |
| Hussain Masjid | Gaya, India |  | `osm:n11690526638` | [map](https://www.openstreetmap.org/node/11690526638) |
| Hussaini | Khammam, India |  | `osm:n798935510` | [map](https://www.openstreetmap.org/node/798935510) |
| Hussaini Masjid | India |  | `osm:n8196831846` | [map](https://www.openstreetmap.org/node/8196831846) |
| Hussaini Masjid | Bidar, India |  | `osm:n8196831890` | [map](https://www.openstreetmap.org/node/8196831890) |
| Hussainia Masjid | India |  | `osm:n6853049409` | [map](https://www.openstreetmap.org/node/6853049409) |
| Ihsan thabliq jamaath | Kanayannur, India |  | `osm:n8399948719` | [map](https://www.openstreetmap.org/node/8399948719) |
| JAMAAT E ISLAMI JUMA MASJID | Malappuram, India |  | `osm:w892166607` | [map](https://www.openstreetmap.org/way/892166607) |
| JAMATH MOSQUE | India |  | `osm:w984833994` | [map](https://www.openstreetmap.org/way/984833994) |
| Jamaat - E - Islami Perinthalmanna Masjid | Malappuram, India |  | `osm:w403938891` | [map](https://www.openstreetmap.org/way/403938891) |
| Jamaath Islamia Juma Masjid | Ponnāni, India |  | `osm:w950034974` | [map](https://www.openstreetmap.org/way/950034974) |
| Jamaath Palli | Thrissur, India |  | `osm:w902298087` | [map](https://www.openstreetmap.org/way/902298087) |
| Jamat islami marquz masjid | Alappuzha, India |  | `osm:n3951230836` | [map](https://www.openstreetmap.org/node/3951230836) |
| Jamath Islami Masjid | Malappuram, India |  | `osm:n4210682397` | [map](https://www.openstreetmap.org/node/4210682397) |
| Jamath Islami Mosque | Malappuram, India |  | `osm:w798238134` | [map](https://www.openstreetmap.org/way/798238134) |
| Jamath islami mosque | Malappuram, India |  | `osm:w798631377` | [map](https://www.openstreetmap.org/way/798631377) |
| Jamia Masjid Ahle -sunnatul-jamat | Kalaburagi, India |  | `osm:n8196832107` | [map](https://www.openstreetmap.org/node/8196832107) |
| Juma Masjid Noor Jamath | Kanayannur, India |  | `osm:w798346564` | [map](https://www.openstreetmap.org/way/798346564) |
| Khoja Sunnat Jamat Masjid | Mumbai, India |  | `osm:w207538305` | [map](https://www.openstreetmap.org/way/207538305) |
| Kulathupuzha Muslim Jamath | India |  | `osm:w894110511` | [map](https://www.openstreetmap.org/way/894110511) |
| Kummil Muslim Jamaath | India |  | `osm:n8407735931` | [map](https://www.openstreetmap.org/node/8407735931) |
| Kunnathery Muslim Jamaath | Kanayannur, India |  | `osm:w798036832` | [map](https://www.openstreetmap.org/way/798036832) |
| Kuttivattom Jamaath | Kollam, India |  | `osm:w948366359` | [map](https://www.openstreetmap.org/way/948366359) |
| Lababin Line Mosque, Ahalesunnathwal Jamat | Rajamahendravaram, India |  | `osm:n3076408338` | [map](https://www.openstreetmap.org/node/3076408338) |
| Manchalloor Kundayam Hanafi Muslim Jamaath | India |  | `osm:w1266963397` | [map](https://www.openstreetmap.org/way/1266963397) |
| Masjeed E Khaleel-Hussain | Kurnool, India |  | `osm:w628271040` | [map](https://www.openstreetmap.org/way/628271040) |
| Masjid E Fatima | Vijayapura, India |  | `osm:n8196832906` | [map](https://www.openstreetmap.org/node/8196832906) |
| Masjid E NOOR (Ahle SUNNAT wal Jamaat) | Ramagundam, India |  | `osm:n6847212604` | [map](https://www.openstreetmap.org/node/6847212604) |
| Masjid E Shahabuddin ( Ahle Sunnat O Jamat ) Gurmitkal | India |  | `osm:n8196832830` | [map](https://www.openstreetmap.org/node/8196832830) |
| Masjid Fatima | India |  | `osm:n13790874747` | [map](https://www.openstreetmap.org/node/13790874747) |
| Masjid Hussain | Srinagar, India |  | `osm:n14019720931` | [map](https://www.openstreetmap.org/node/14019720931) |
| Masjid un Nabi (Ahle Sunnat wal Jamaat) | Karīmnagar, India |  | `osm:n6837577463` | [map](https://www.openstreetmap.org/node/6837577463) |
| Masjid-e-Hussaini | Hyderabad, India |  | `osm:n8044187668` | [map](https://www.openstreetmap.org/node/8044187668) |
| Masjidun Noor Sunnath Jamaath Mosque | India |  | `osm:n6132086055` | [map](https://www.openstreetmap.org/node/6132086055) |
| Momin Jamat Chand Masjid | Vijayapura, India |  | `osm:n8196832841` | [map](https://www.openstreetmap.org/node/8196832841) |
| Mosque - Kerala Muslim Jamaat | Coimbatore, India |  | `osm:n4235065590` | [map](https://www.openstreetmap.org/node/4235065590) |
| Noorani Masjid (ahle Sunnatul Jamat) | India |  | `osm:n8196834534` | [map](https://www.openstreetmap.org/node/8196834534) |
| Pallipady Sunni Jamath | Kanayannur, India |  | `osm:n8399909881` | [map](https://www.openstreetmap.org/node/8399909881) |
| Pallipuram Pariyarathunkara Muslim Jamaath | Thiruvananthapuram, India |  | `osm:n8308177243` | [map](https://www.openstreetmap.org/node/8308177243) |
| Poredom Muslim Jamaath | Kollam, India |  | `osm:n5368250321` | [map](https://www.openstreetmap.org/node/5368250321) |
| Sara Bee Jamath Masjid. | Ballari, India |  | `osm:n8196834493` | [map](https://www.openstreetmap.org/node/8196834493) |
| Shafiya Hayathul Islam Sunnath Jamath Masjith | Kurichchi, India |  | `osm:n3127128477` | [map](https://www.openstreetmap.org/node/3127128477) |
| Sirsi a Masjid E Fatima | Bidar, India |  | `osm:n8196831840` | [map](https://www.openstreetmap.org/node/8196831840) |
| Sunnah Jamaat Jumuah Masjid | Kanchipuram, India |  | `osm:n12837188990` | [map](https://www.openstreetmap.org/node/12837188990) |
| Sunnat Jamat Jamiya Masjid Afaraj Mohalla..borgaun | Ichalkaranji, India |  | `osm:n8196833115` | [map](https://www.openstreetmap.org/node/8196833115) |
| Thaikkad Mahal Jamaath Niskarapalli | Thrissur, India |  | `osm:w757772152` | [map](https://www.openstreetmap.org/way/757772152) |
| Thrikkakara Jamaath Masjid | Kanayannur, India |  | `osm:n14411620164` | [map](https://www.openstreetmap.org/node/14411620164) |
| V.A. Jassim Hussain Masjid | Athikkadai, India |  | `osm:w1365438167` | [map](https://www.openstreetmap.org/way/1365438167) |
| Vadakara Muslim Jamath | Kochi, India |  | `osm:n7515058830` | [map](https://www.openstreetmap.org/node/7515058830) |
| Velloor Muslim Jamath | Kochi, India |  | `osm:n7505640658` | [map](https://www.openstreetmap.org/node/7505640658) |
| Vilayanthoor Muslim Jamath | Odanavattom, India |  | `osm:w961003692` | [map](https://www.openstreetmap.org/way/961003692) |
| Zainab Masjid | Karīmnagar, India |  | `osm:n6837577456` | [map](https://www.openstreetmap.org/node/6837577456) |
| jamaat e islami Juma masjid | Malappuram, India |  | `osm:n4664867889` | [map](https://www.openstreetmap.org/node/4664867889) |
| jamaat palli | Thrissur, India |  | `osm:n7511941373` | [map](https://www.openstreetmap.org/node/7511941373) |
| jamath e islami musjid | Kozhikode, India |  | `osm:n7518612009` | [map](https://www.openstreetmap.org/node/7518612009) |
| masjid jamat islami | Thrissur, India |  | `osm:n7111424712` | [map](https://www.openstreetmap.org/node/7111424712) |
| medavathukkal muslim jamaath kazhakuttom town masjid | Thiruvananthapuram, India |  | `osm:n14078792773` | [map](https://www.openstreetmap.org/node/14078792773) |
| muhideen muslim jamaath | India |  | `osm:n14001916582` | [map](https://www.openstreetmap.org/node/14001916582) |
| nettikunnu muslim jamaath | India |  | `osm:n8761930713` | [map](https://www.openstreetmap.org/node/8761930713) |
| perinthalmanna thableeg jamat masjid | Malappuram, India |  | `osm:n8289575935` | [map](https://www.openstreetmap.org/node/8289575935) |
| Abdul al-Husen Al-Uqabi Mosque | Baghdad, Iraq |  | `osm:n12213550911` | [map](https://www.openstreetmap.org/node/12213550911) |
| Al-Hussain Bin Ali Mosque | Al Fallūjah, Iraq |  | `osm:n4592207191` | [map](https://www.openstreetmap.org/node/4592207191) |
| Al-Husseini camp | Karbala, Iraq |  | `osm:w1161247061` | [map](https://www.openstreetmap.org/way/1161247061) |
| Al-Imam Al-Husain Mosque | Sadr City, Iraq |  | `osm:n12195435627` | [map](https://www.openstreetmap.org/node/12195435627) |
| Al-Imam Husain mosque | Sadr City, Iraq |  | `osm:n12215758302` | [map](https://www.openstreetmap.org/node/12215758302) |
| El Basha mosque | Mosul, Iraq |  | `osm:n12922622282` | [map](https://www.openstreetmap.org/node/12922622282) |
| Husen Mula Salih Mosque | سلێمانی, Iraq |  | `osm:n5497447821` | [map](https://www.openstreetmap.org/node/5497447821) |
| Maftul Husain al Karkush | Qal‘at Sukkar, Iraq |  | `osm:n2485675850` | [map](https://www.openstreetmap.org/node/2485675850) |
| Sayyidna al-Hussein Mosque | الرمادي ,5كيلو, Iraq |  | `osm:n11554572137` | [map](https://www.openstreetmap.org/node/11554572137) |
| جامع الإمام الحسين | Karbala, Iraq |  | `osm:n11700102083` | [map](https://www.openstreetmap.org/node/11700102083) |
| جامع الإمام الحسين | Iraq |  | `osm:w1356956020` | [map](https://www.openstreetmap.org/way/1356956020) |
| جامع الشهيد حسين الحديدي | Baqubah, Iraq |  | `osm:n11951663011` | [map](https://www.openstreetmap.org/node/11951663011) |
| جامع تحسين صوراني | Kirkuk, Iraq |  | `osm:w1153833371` | [map](https://www.openstreetmap.org/way/1153833371) |
| جامع عبدالحسين ابوالجت | Basrah, Iraq |  | `osm:n5140873823` | [map](https://www.openstreetmap.org/node/5140873823) |
| جامع علي ابن الحسين | Az Zubayr, Iraq |  | `osm:n5154190155` | [map](https://www.openstreetmap.org/node/5154190155) |
| مرقد الامام علي ابن الحسين | Abu Gharaq, Iraq |  | `osm:w417322978` | [map](https://www.openstreetmap.org/way/417322978) |
| مزگه‌وتی تحسین بحركه‌یی | Khasnahzān, Iraq |  | `osm:w980547097` | [map](https://www.openstreetmap.org/way/980547097) |
| مسجد الإمام الحسين | Abū Ghurayb, Iraq |  | `osm:n4235507790` | [map](https://www.openstreetmap.org/node/4235507790) |
| مسجد الامام الحسين ع | Kufa, Iraq |  | `osm:n6159387461` | [map](https://www.openstreetmap.org/node/6159387461) |
| Mosque Hussain | Kenya |  | `osm:n10989550055` | [map](https://www.openstreetmap.org/node/10989550055) |
| Al Zahraa Mosque | Nabatîyé et Tahta, Lebanon |  | `osm:w740443359` | [map](https://www.openstreetmap.org/way/740443359) |
| Masjed Al Imam el Husein | Nabatîyé et Tahta, Lebanon |  | `osm:w1322719452` | [map](https://www.openstreetmap.org/way/1322719452) |
| Masjid al Abbasiyye | Tyre, Lebanon |  | `osm:w1330749762` | [map](https://www.openstreetmap.org/way/1330749762) |
| fatima al zahraa mosque | Tripoli, Lebanon |  | `osm:w508756151` | [map](https://www.openstreetmap.org/way/508756151) |
| مقام السيدة صفية بنت الحسين عليه السلام | Lebanon |  | `osm:w1526239220` | [map](https://www.openstreetmap.org/way/1526239220) |
| Abbas | Karachi, Pakistan |  | `osm:n7874128516` | [map](https://www.openstreetmap.org/node/7874128516) |
| Abbasi Mosque | Pakistan |  | `osm:w327008237` | [map](https://www.openstreetmap.org/way/327008237) |
| Aishoria Muslim Junejo Jamaat | Karachi, Pakistan |  | `osm:n6696506313` | [map](https://www.openstreetmap.org/node/6696506313) |
| Akhari Aram Sir Khizer Hussain | Kallar Syedan, Pakistan |  | `osm:n13724452462` | [map](https://www.openstreetmap.org/node/13724452462) |
| Faizan Abbas (Website Developer) | Karachi, Pakistan |  | `osm:n12289983666` | [map](https://www.openstreetmap.org/node/12289983666) |
| Fatima | Karachi, Pakistan |  | `osm:n4775195944` | [map](https://www.openstreetmap.org/node/4775195944) |
| Fatima | Karachi, Pakistan |  | `osm:n5232538119` | [map](https://www.openstreetmap.org/node/5232538119) |
| Fatima | Hyderabad, Pakistan |  | `osm:n8343698938` | [map](https://www.openstreetmap.org/node/8343698938) |
| Fatima | Karachi, Pakistan |  | `osm:w792435410` | [map](https://www.openstreetmap.org/way/792435410) |
| Fatima Masjid | Karachi, Pakistan |  | `osm:n4786500663` | [map](https://www.openstreetmap.org/node/4786500663) |
| Fatima Masjid | Gujranwala, Pakistan |  | `osm:n10981730771` | [map](https://www.openstreetmap.org/node/10981730771) |
| Fatima Mosque | فیصل آباد, Pakistan |  | `osm:n5273202191` | [map](https://www.openstreetmap.org/node/5273202191) |
| Fatima Zohra Masjid | Lahore, Pakistan |  | `osm:w703261065` | [map](https://www.openstreetmap.org/way/703261065) |
| Fatima az-Zohra | Karachi, Pakistan |  | `osm:w690862840` | [map](https://www.openstreetmap.org/way/690862840) |
| Fatimi | Karachi, Pakistan |  | `osm:n4793640242` | [map](https://www.openstreetmap.org/node/4793640242) |
| Gauraka Shah Hussain Mosque | Pakistan |  | `osm:n4315896817` | [map](https://www.openstreetmap.org/node/4315896817) |
| Gauraka Shah Hussain Mosque Old | Pakistan |  | `osm:n4315896795` | [map](https://www.openstreetmap.org/node/4315896795) |
| Hussain Bux Chishti | Multan, Pakistan |  | `osm:n8362709145` | [map](https://www.openstreetmap.org/node/8362709145) |
| Hussain Ziarat | Kohat, Pakistan |  | `osm:w1375431283` | [map](https://www.openstreetmap.org/way/1375431283) |
| Hussaini | Karachi, Pakistan |  | `osm:n8447308006` | [map](https://www.openstreetmap.org/node/8447308006) |
| Hussaini | Karachi, Pakistan |  | `osm:w735326396` | [map](https://www.openstreetmap.org/way/735326396) |
| Jafria Masjid Mahallah Jamatan Wala | Pakistan |  | `osm:n4318720569` | [map](https://www.openstreetmap.org/node/4318720569) |
| Jama Masjid Anees-e-Fatima | karachi, Pakistan |  | `osm:n12258155170` | [map](https://www.openstreetmap.org/node/12258155170) |
| Jama Masjid Fatima جامع مسجد فاطمہ رضی اللہ عنہا | karachi, Pakistan |  | `osm:n12221981390` | [map](https://www.openstreetmap.org/node/12221981390) |
| Jama Masjid Zahra (SA) Masam Abad Pakora | Pakistan |  | `osm:n13589286615` | [map](https://www.openstreetmap.org/node/13589286615) |
| Jama Masjid Zainab | Karachi, Pakistan |  | `osm:n12250209926` | [map](https://www.openstreetmap.org/node/12250209926) |
| Jamaat E Durood O Salam۔ جماعت درود و سلام | Karachi, Pakistan |  | `osm:n12169769235` | [map](https://www.openstreetmap.org/node/12169769235) |
| Jamat-I-Islami | Shahdara Bagh, Pakistan |  | `osm:n4910219520` | [map](https://www.openstreetmap.org/node/4910219520) |
| Jamatkhan No 12 Chandnichowk | Gilgit, Pakistan |  | `osm:w1276317546` | [map](https://www.openstreetmap.org/way/1276317546) |
| Jamatkhan No 2 Princabad | Gilgit, Pakistan |  | `osm:w1276317543` | [map](https://www.openstreetmap.org/way/1276317543) |
| Jamia Masjid Abbasia | Karachi, Pakistan |  | `osm:n12124641004` | [map](https://www.openstreetmap.org/node/12124641004) |
| Jamia Masjid Abbasia | اسلام آباد, Pakistan |  | `osm:n4963837803` | [map](https://www.openstreetmap.org/node/4963837803) |
| Jamia Masjid Fatima | Karachi, Pakistan |  | `osm:n12269148742` | [map](https://www.openstreetmap.org/node/12269148742) |
| Jamia Masjid Fatima | Shahdara, Pakistan |  | `osm:n4910219650` | [map](https://www.openstreetmap.org/node/4910219650) |
| Jamia Masjid Fatima | Rawalpindi, Pakistan |  | `osm:w1497602100` | [map](https://www.openstreetmap.org/way/1497602100) |
| Jamia Masjid Fatima | Lahore, Pakistan |  | `osm:w543665070` | [map](https://www.openstreetmap.org/way/543665070) |
| Jamia Masjid Fatima tuz Zahra رضی اللّٰہ تعالٰی عنہا | Karachi, Pakistan |  | `osm:n12215879929` | [map](https://www.openstreetmap.org/node/12215879929) |
| Jamia Masjid Hussain | Rawalpindi, Pakistan |  | `osm:n6186230987` | [map](https://www.openstreetmap.org/node/6186230987) |
| Jamia Masjid Hussain bin Ali | Karachi, Pakistan |  | `osm:n12206698054` | [map](https://www.openstreetmap.org/node/12206698054) |
| Jamia Masjid Zahra | اسلام آباد, Pakistan |  | `osm:w260144189` | [map](https://www.openstreetmap.org/way/260144189) |
| Jamia Mosque Fatima | Karachi, Pakistan |  | `osm:n4767542705` | [map](https://www.openstreetmap.org/node/4767542705) |
| Jamia Mosque Fatima Gosya | Model Town, Pakistan |  | `osm:w702606977` | [map](https://www.openstreetmap.org/way/702606977) |
| Markaz Ahl-e-Sunnat-o-Jamat Pakistan | Karachi, Pakistan |  | `osm:n12241571714` | [map](https://www.openstreetmap.org/node/12241571714) |
| Masjid Ahle sunat wal jamat | Attock City, Pakistan |  | `osm:n3387440401` | [map](https://www.openstreetmap.org/node/3387440401) |
| Masjid Faizan E Imam Hussain | Karachi, Pakistan |  | `osm:n12250547637` | [map](https://www.openstreetmap.org/node/12250547637) |
| Masjid Faizane Hussain | Karachi, Pakistan |  | `osm:n12251371883` | [map](https://www.openstreetmap.org/node/12251371883) |
| Masjid Fezan-e- Fatima | Karachi, Pakistan |  | `osm:n12218993128` | [map](https://www.openstreetmap.org/node/12218993128) |
| Masjid Hazrat Abdullah bin Abbas | Peshawar, Pakistan |  | `osm:w442737794` | [map](https://www.openstreetmap.org/way/442737794) |
| Masjid Ibne Abbas | Gujranwala, Pakistan |  | `osm:n4905831288` | [map](https://www.openstreetmap.org/node/4905831288) |
| Masjid Imam Hussain Mujtaba - Maymar | Karachi, Pakistan |  | `osm:n5068325823` | [map](https://www.openstreetmap.org/node/5068325823) |
| Masjid ul Muslimeen, Markaz Jamaat-ul-Muslimeen | Karachi, Pakistan |  | `osm:n4767455652` | [map](https://www.openstreetmap.org/node/4767455652) |
| Masjid-e-Fatima Zehra | Karachi, Pakistan |  | `osm:n12157527222` | [map](https://www.openstreetmap.org/node/12157527222) |
| Masjid-ul-muslimeen(Azizabad)(Jamaat-ul-Muslimeen) | karachi, Pakistan |  | `osm:n12147909214` | [map](https://www.openstreetmap.org/node/12147909214) |
| Mosque Amir Hussein | Pakistan |  | `osm:n4307030944` | [map](https://www.openstreetmap.org/node/4307030944) |
| Mulazim Hussain Wadani Masjid | Dera Ghazi Khan, Pakistan |  | `osm:n4382922118` | [map](https://www.openstreetmap.org/node/4382922118) |
| Shabeeh Zareeh Imam Hussain Ibne Ali (A.S) | Karachi, Pakistan |  | `osm:n12183784826` | [map](https://www.openstreetmap.org/node/12183784826) |
| Shrine of Baba Ghulam Hussein | Sargodha, Pakistan |  | `osm:n8598639438` | [map](https://www.openstreetmap.org/node/8598639438) |
| Shrine of Madhu Lal Hussain | Lahore, Pakistan |  | `osm:w611331223` | [map](https://www.openstreetmap.org/way/611331223) |
| Shrine of Pir Makki | Lahore, Pakistan |  | `osm:w617283943` | [map](https://www.openstreetmap.org/way/617283943) |
| Shrine of Shah Hussain | Sialkot, Pakistan |  | `osm:w902074492` | [map](https://www.openstreetmap.org/way/902074492) |
| Syed Haider Hussain Ziarat | Kohat, Pakistan |  | `osm:w1375431261` | [map](https://www.openstreetmap.org/way/1375431261) |
| Syed Shah Gul Hussain Mian Ziarat | Kohat, Pakistan |  | `osm:w1375431286` | [map](https://www.openstreetmap.org/way/1375431286) |
| Zainab | Karachi, Pakistan |  | `osm:n4781334419` | [map](https://www.openstreetmap.org/node/4781334419) |
| Zainab | Karachi, Pakistan |  | `osm:w516550537` | [map](https://www.openstreetmap.org/way/516550537) |
| Zainab Masjid | Karachi, Pakistan |  | `osm:n12213542124` | [map](https://www.openstreetmap.org/node/12213542124) |
| Ziarat Jaffar Hussain Syed | Pakistan |  | `osm:w1218996835` | [map](https://www.openstreetmap.org/way/1218996835) |
| Ziarat Syed Agha Hussain Syed | Pakistan |  | `osm:w1217625095` | [map](https://www.openstreetmap.org/way/1217625095) |
| fatima masjid | Kamalia, Pakistan |  | `osm:w449024265` | [map](https://www.openstreetmap.org/way/449024265) |
| jamia masjid imam hussain | Rawalpindi, Pakistan |  | `osm:n4975622812` | [map](https://www.openstreetmap.org/node/4975622812) |
| مسجد حسین عسکری | سکردو, Pakistan |  | `osm:n6349331837` | [map](https://www.openstreetmap.org/node/6349331837) |
| Abulfadhil Abbas | Tanga, Tanzania |  | `osm:n9115152768` | [map](https://www.openstreetmap.org/node/9115152768) |
| Bait-Un-Nur Mosque, Ahmadiyya Muslim Jamaat, Tanzania | Iringa, Tanzania |  | `osm:n14028233202` | [map](https://www.openstreetmap.org/node/14028233202) |
| Jamatkana Masjid | Dar es salaam, Tanzania |  | `osm:n6408627654` | [map](https://www.openstreetmap.org/node/6408627654) |
| AL-Jamat-Ul-Muslimin of Bangladesh | Northampton, United Kingdom |  | `osm:w138128170` | [map](https://www.openstreetmap.org/way/138128170) |
| Abuzahra Mosque | Bradford, United Kingdom |  | `osm:w1428168792` | [map](https://www.openstreetmap.org/way/1428168792) |
| Al Falah Islamic Education Centre | Slough, United Kingdom | https://www.alfalahcentre.org/ | `osm:w1172468596` | [map](https://www.openstreetmap.org/way/1172468596) |
| Al Jamia Al Zahra | Huddersfield, United Kingdom |  | `osm:w1428112289` | [map](https://www.openstreetmap.org/way/1428112289) |
| Al Mahdi Centre | Fareham, United Kingdom | https://www.almahdi.org.uk/ | `osm:w654524908` | [map](https://www.openstreetmap.org/way/654524908) |
| Al Mahdi Centre | Sheffield, United Kingdom |  | `osm:w127886464` | [map](https://www.openstreetmap.org/way/127886464) |
| Al Zahra Foundation | Nottingham, United Kingdom | http://www.alzahrafoundation.org.uk/ | `osm:w241950400` | [map](https://www.openstreetmap.org/way/241950400) |
| Bangladesh Islamic Education Centre | Oxford, United Kingdom |  | `osm:n2381285103` | [map](https://www.openstreetmap.org/node/2381285103) |
| Fatima Community Centre | Sheffield, United Kingdom |  | `osm:w121296432` | [map](https://www.openstreetmap.org/way/121296432) |
| Hussainia Islamic Mission | Bradford, United Kingdom |  | `osm:w1428008826` | [map](https://www.openstreetmap.org/way/1428008826) |
| Hussainiat Al Zahra | Middlesbrough, United Kingdom |  | `osm:w1223281346` | [map](https://www.openstreetmap.org/way/1223281346) |
| Husseini mosque | Harrow, United Kingdom |  | `osm:w45047372` | [map](https://www.openstreetmap.org/way/45047372) |
| Jalalia Sunni Jami Masjid & Islamic Education Centre | Walsall, United Kingdom |  | `osm:w361778574` | [map](https://www.openstreetmap.org/way/361778574) |
| Jamatia Islamic Centre | Birmingham, United Kingdom |  | `osm:w67297543` | [map](https://www.openstreetmap.org/way/67297543) |
| Jameah Fatimiah Mosque | Nottingham, United Kingdom |  | `osm:w184923960` | [map](https://www.openstreetmap.org/way/184923960) |
| Juma Jamat Mosque | Birmingham, United Kingdom |  | `osm:w258406537` | [map](https://www.openstreetmap.org/way/258406537) |
| Madinat Al-Zahra Grand Mosque | Bradford, United Kingdom |  | `osm:n13127956384` | [map](https://www.openstreetmap.org/node/13127956384) |
| Madrassa Abbassiya | Bradford, United Kingdom |  | `osm:w591566854` | [map](https://www.openstreetmap.org/way/591566854) |
| Masjid Ahl Al-Sunnah | Bolton, United Kingdom |  | `osm:w741950152` | [map](https://www.openstreetmap.org/way/741950152) |
| Surma Islamic Education Centre Madrassa & Masjid | Birmingham, United Kingdom |  | `osm:w275263095` | [map](https://www.openstreetmap.org/way/275263095) |
| Al-Mahdi Foundation | Brooklyn, United States |  | `osm:n357624315` | [map](https://www.openstreetmap.org/node/357624315) |
| Belleville Masjid & Islamic Education Center | Belleville, United States |  | `osm:n3898324716` | [map](https://www.openstreetmap.org/node/3898324716) |
| Dar E Hussain | Bordentown Township, United States |  | `osm:w1575911193` | [map](https://www.openstreetmap.org/way/1575911193) |
| El-Zahra Islamic Center - Midland Park | Midland Park, United States |  | `osm:w332807105` | [map](https://www.openstreetmap.org/way/332807105) |
| Husseini Islamic Center | Sanford, United States |  | `osm:w946141256` | [map](https://www.openstreetmap.org/way/946141256) |
| Islamic Education Center of Pennsylvania | Allentown, United States |  | `osm:w507110430` | [map](https://www.openstreetmap.org/way/507110430) |
| Jamaat Ibad Ar-Rahman | Durham, United States |  | `osm:w116425040` | [map](https://www.openstreetmap.org/way/116425040) |
| Jamaat al-Muslimeen | Baltimore, United States |  | `osm:w336351792` | [map](https://www.openstreetmap.org/way/336351792) |
| Majid Fatima | Manhattan, United States |  | `osm:n5891703233` | [map](https://www.openstreetmap.org/node/5891703233) |
| Masjid Jamaat Ul Muttaqeen | Miami Gardens, United States | http://mjum.org | `osm:n14434914901` | [map](https://www.openstreetmap.org/node/14434914901) |
| Shawnee Mission Islamic Education Center | Overland Park, United States | https://smiec.org/ | `osm:w614913363` | [map](https://www.openstreetmap.org/way/614913363) |

## Another tradition

Tagged Shia on OpenStreetMap, left out because the name says Ismaili, Bohra or Alevi.

| Name | City | Website | Key | |
| --- | --- | --- | --- | --- |
| Jomat Khana-e- Ismailia | Kabul, Afghanistan |  | `osm:n1732057629` | [map](https://www.openstreetmap.org/node/1732057629) |
| Alevitischer Kulturverein Jenbach | Jenbach, Austria |  | `osm:n3206756383` | [map](https://www.openstreetmap.org/node/3206756383) |
| Alevitischer Kulturverein Ternitz | Ternitz, Austria |  | `osm:n5262885450` | [map](https://www.openstreetmap.org/node/5262885450) |
| Alevitischer Kulturverein Vorarlberg | Weiler, Austria |  | `osm:n8740326155` | [map](https://www.openstreetmap.org/node/8740326155) |
| Alevitischer Kulturverein Wr. Neustadt | Wiener Neustadt, Austria |  | `osm:n5262889434` | [map](https://www.openstreetmap.org/node/5262889434) |
| Cem Alevitischer Kulturverein Vorarlberg | Lauterach, Austria |  | `osm:n3027782633` | [map](https://www.openstreetmap.org/node/3027782633) |
| Freizeit- und Kulturzentrum der anatolischen Aleviten in Tirol | Innsbruck, Austria |  | `osm:w107677889` | [map](https://www.openstreetmap.org/way/107677889) |
| Kulturverein der Aleviten von Wien | Wien, Austria |  | `osm:n5262889990` | [map](https://www.openstreetmap.org/node/5262889990) |
| Anjuman-e-Fakhri Dawoodi Bohra Jamaat | Mississauga, Canada |  | `osm:w33710731` | [map](https://www.openstreetmap.org/way/33710731) |
| Don Mills Jamatkhana | East York, Canada |  | `osm:n2439628508` | [map](https://www.openstreetmap.org/node/2439628508) |
| Ismaili Community Center And Jamatkhana | Vancouver, Canada | https://the.ismaili/ | `osm:w23779939` | [map](https://www.openstreetmap.org/way/23779939) |
| Ismaili Community Center and Jamatkhana - Edmonton Belle Rive | Edmonton, Canada |  | `osm:w326626732` | [map](https://www.openstreetmap.org/way/326626732) |
| Ismaili Jamat Khana | Gloucester, Canada |  | `osm:w275527293` | [map](https://www.openstreetmap.org/way/275527293) |
| Ismaili Jamatkhana | Oshawa, Canada |  | `osm:w76828887` | [map](https://www.openstreetmap.org/way/76828887) |
| Ismaili Jamatkhana | Burnaby, Canada |  | `osm:w551587254` | [map](https://www.openstreetmap.org/way/551587254) |
| Ismaili Jamatkhana | Burnaby, Canada |  | `osm:w551587255` | [map](https://www.openstreetmap.org/way/551587255) |
| Ismaili Jamatkhana & Centre | Calgary, Canada |  | `osm:w115590438` | [map](https://www.openstreetmap.org/way/115590438) |
| Ismaili Jamatkhana Richmond | Richmond, Canada |  | `osm:w907151259` | [map](https://www.openstreetmap.org/way/907151259) |
| Ismaili Jamatkhana Scarborough | Toronto, Canada | https://ismaili.net/heritage/node/21420 | `osm:w59024052` | [map](https://www.openstreetmap.org/way/59024052) |
| Ismaili Jamatkhanas | Nanaimo, Canada |  | `osm:n8815287599` | [map](https://www.openstreetmap.org/node/8815287599) |
| Westwinds Ismaili Jamatkhana | Calgary, Canada |  | `osm:w539300125` | [map](https://www.openstreetmap.org/way/539300125) |
| Bohra Mosque | Panvel, India |  | `osm:w385236980` | [map](https://www.openstreetmap.org/way/385236980) |
| Ismaili Jamatkhana | Verāval, India |  | `osm:n7945419258` | [map](https://www.openstreetmap.org/node/7945419258) |
| Ismaili Jamatkhana | Rāj-Nāndgaon, India |  | `osm:w421337524` | [map](https://www.openstreetmap.org/way/421337524) |
| Jamaat Khana Masjid | New Delhi, India |  | `osm:w103505908` | [map](https://www.openstreetmap.org/way/103505908) |
| Khoja Jamat Khana | Bhayandar, India |  | `osm:n4659330131` | [map](https://www.openstreetmap.org/node/4659330131) |
| Mahdavia-masjid-e-jamat khana | Amravati, India |  | `osm:n4903150811` | [map](https://www.openstreetmap.org/node/4903150811) |
| Saifee Masjid | Mumbai, India |  | `osm:w356531814` | [map](https://www.openstreetmap.org/way/356531814) |
| Shi'a Imami Ismaili Jamatkhana | Nagpur, India |  | `osm:w463130904` | [map](https://www.openstreetmap.org/way/463130904) |
| Shia Imami Ismaili Jamat Khana | Hyderabad, India |  | `osm:w116942274` | [map](https://www.openstreetmap.org/way/116942274) |
| Shia Imami Ismaili Jamatkhana | Mumbai, India |  | `osm:w255363748` | [map](https://www.openstreetmap.org/way/255363748) |
| Shia Imami Ismaili Khoja Jamatkhana | Malkajgiri, India |  | `osm:w274794922` | [map](https://www.openstreetmap.org/way/274794922) |
| Shia Imami Ismaili Muslim Kabrastan | Bhayandar, India |  | `osm:w1382488968` | [map](https://www.openstreetmap.org/way/1382488968) |
| The Shia Imami Ismaili Jamatkhana | Gondiā, India |  | `osm:n4744750977` | [map](https://www.openstreetmap.org/node/4744750977) |
| The Shia Imami Ismaili Muslim Kabrastan | Mumbai, India |  | `osm:w193632142` | [map](https://www.openstreetmap.org/way/193632142) |
| Dawoodi Bohra Islamic Cemetery | George Town, Malaysia |  | `osm:w264424792` | [map](https://www.openstreetmap.org/way/264424792) |
| Aga Khanabad Jamatkhana | Pakistan |  | `osm:w1335071088` | [map](https://www.openstreetmap.org/way/1335071088) |
| Agha Khan Jamat Khana | Karachi, Pakistan |  | `osm:n5079542909` | [map](https://www.openstreetmap.org/node/5079542909) |
| Al-Hadi Jamat Khana | Gilgit, Pakistan |  | `osm:w398340422` | [map](https://www.openstreetmap.org/way/398340422) |
| Badri (Dawoodi Bohra) | Lahore, Pakistan |  | `osm:w617277466` | [map](https://www.openstreetmap.org/way/617277466) |
| Clifton Jamatkhana | Karachi, Pakistan |  | `osm:w734642251` | [map](https://www.openstreetmap.org/way/734642251) |
| Dakhni Jamaat Khana | Karachi, Pakistan |  | `osm:w694364687` | [map](https://www.openstreetmap.org/way/694364687) |
| Dorkhan Jamatkhana | Pakistan |  | `osm:w966709055` | [map](https://www.openstreetmap.org/way/966709055) |
| Galeh Jamatkhana | Pakistan |  | `osm:w625909613` | [map](https://www.openstreetmap.org/way/625909613) |
| Garden Jamatkhana | Karachi, Pakistan |  | `osm:n5281786566` | [map](https://www.openstreetmap.org/node/5281786566) |
| Ismaili Jamaat Khana | Lahore, Pakistan |  | `osm:w620980718` | [map](https://www.openstreetmap.org/way/620980718) |
| Ismaili Jamatkhana | Karachi, Pakistan |  | `osm:w681014413` | [map](https://www.openstreetmap.org/way/681014413) |
| Jamat Khana | Karachi, Pakistan |  | `osm:w693278314` | [map](https://www.openstreetmap.org/way/693278314) |
| Jamat Khana | Pakistan |  | `osm:w1210160558` | [map](https://www.openstreetmap.org/way/1210160558) |
| Jamat Khana # 1 Baig Market | Gilgit, Pakistan |  | `osm:w1276317547` | [map](https://www.openstreetmap.org/way/1276317547) |
| Jamat Khana No 3 Al Hadi | Sultanabad, Pakistan |  | `osm:n10045513739` | [map](https://www.openstreetmap.org/node/10045513739) |
| Jamat Khana No 4, Glodas | Sultanabad, Pakistan |  | `osm:n10045513740` | [map](https://www.openstreetmap.org/node/10045513740) |
| Jamat Khana No.1 Darkhana | Sultanabad, Pakistan |  | `osm:n4010978645` | [map](https://www.openstreetmap.org/node/4010978645) |
| Jamat Khana No2, Gutum | Sultanabad, Pakistan |  | `osm:n10045513737` | [map](https://www.openstreetmap.org/node/10045513737) |
| Jamatkhana No 13 | Gilgit, Pakistan |  | `osm:w1276317549` | [map](https://www.openstreetmap.org/way/1276317549) |
| Jamatkhana No 3 Chikaskot | Gilgit, Pakistan |  | `osm:w1276317550` | [map](https://www.openstreetmap.org/way/1276317550) |
| Jamatkhana No 4 | Gilgit, Pakistan |  | `osm:w1276317552` | [map](https://www.openstreetmap.org/way/1276317552) |
| Jamatkhana No 7 | Gilgit, Pakistan |  | `osm:w1276317548` | [map](https://www.openstreetmap.org/way/1276317548) |
| Jamatkhana No 8 Majokal | Gilgit, Pakistan |  | `osm:w1276317553` | [map](https://www.openstreetmap.org/way/1276317553) |
| Karimabad Jamat Khana | اسلام آباد, Pakistan |  | `osm:w497414884` | [map](https://www.openstreetmap.org/way/497414884) |
| Karimabad Jamatkhana | Karachi, Pakistan |  | `osm:n5083902069` | [map](https://www.openstreetmap.org/node/5083902069) |
| Khatri Jamaat Khana | Karachi, Pakistan |  | `osm:n5123962241` | [map](https://www.openstreetmap.org/node/5123962241) |
| Khomer Jamat Khana | Gilgit, Pakistan |  | `osm:n10657650217` | [map](https://www.openstreetmap.org/node/10657650217) |
| Kutchi Memon Jamaat Khana | Karachi, Pakistan |  | `osm:w723895492` | [map](https://www.openstreetmap.org/way/723895492) |
| Lassi Jamaat Khana | Karachi, Pakistan |  | `osm:w721027419` | [map](https://www.openstreetmap.org/way/721027419) |
| Mogh Jamatkhana | Pakistan |  | `osm:w638684825` | [map](https://www.openstreetmap.org/way/638684825) |
| Mogh Neezh Jamatkhana | Pakistan |  | `osm:w638684300` | [map](https://www.openstreetmap.org/way/638684300) |
| Mubarak Jamat Khana | حیدرآباد, Pakistan |  | `osm:n5252216047` | [map](https://www.openstreetmap.org/node/5252216047) |
| Nizari Jamat Khana | Karachi, Pakistan |  | `osm:n4741278059` | [map](https://www.openstreetmap.org/node/4741278059) |
| Okhai Memon Jamat Khana | Karachi, Pakistan |  | `osm:w721030421` | [map](https://www.openstreetmap.org/way/721030421) |
| Ovir Lasht Jamatkhana | Pakistan |  | `osm:w638679983` | [map](https://www.openstreetmap.org/way/638679983) |
| PASKC Jamatkhana | Karachi, Pakistan |  | `osm:n5230413033` | [map](https://www.openstreetmap.org/node/5230413033) |
| Parsan Jamatkhana | Pakistan |  | `osm:w625076617` | [map](https://www.openstreetmap.org/way/625076617) |
| Pattni Jamaat Khana | Karachi, Pakistan |  | `osm:w721027411` | [map](https://www.openstreetmap.org/way/721027411) |
| Platinium Jamat Khana | Karachi, Pakistan |  | `osm:n4710320445` | [map](https://www.openstreetmap.org/node/4710320445) |
| Prince Aga Khan Ismaili Jamaat Khana | Hyderabad, Pakistan |  | `osm:w96690223` | [map](https://www.openstreetmap.org/way/96690223) |
| Prince Colony Jamat Khana | Jutial Gilgit, Pakistan |  | `osm:w397908236` | [map](https://www.openstreetmap.org/way/397908236) |
| Shah Jamatkhana | Pakistan |  | `osm:w638680421` | [map](https://www.openstreetmap.org/way/638680421) |
| Sonikote Jamat Khana | Gilgit, Pakistan |  | `osm:n10931360406` | [map](https://www.openstreetmap.org/node/10931360406) |
| Tayyebiyah Jamaat Khana | Karachi, Pakistan |  | `osm:w688542694` | [map](https://www.openstreetmap.org/way/688542694) |
| Upper Jutial Jamat Khana | Gilgit, Pakistan |  | `osm:n10931336364` | [map](https://www.openstreetmap.org/node/10931336364) |
| Zulfiqarabad Jamat Khana | Gilgit, Pakistan |  | `osm:w397907935` | [map](https://www.openstreetmap.org/way/397907935) |
| central Jamatkhana | Pakistan |  | `osm:n7097785841` | [map](https://www.openstreetmap.org/node/7097785841) |
| Ismaili Centre | Tajikistan |  | `osm:n12076711657` | [map](https://www.openstreetmap.org/node/12076711657) |
| Ismaili Jamatkhana | Tajikistan |  | `osm:n12076711655` | [map](https://www.openstreetmap.org/node/12076711655) |
| Darkhana Jamatkhana [17] | Dar es salaam, Tanzania |  | `osm:w635184168` | [map](https://www.openstreetmap.org/way/635184168) |
| Shi'a Imami Isma'ili Jamatkhana | Tanga, Tanzania |  | `osm:n2258601663` | [map](https://www.openstreetmap.org/node/2258601663) |
| Alevitisch Cultureel Centrum | Zwolle, The Netherlands |  | `osm:n7320072414` | [map](https://www.openstreetmap.org/node/7320072414) |
| Gökçeada Cemevi | Çanakkale, Turkey |  | `osm:w1104795788` | [map](https://www.openstreetmap.org/way/1104795788) |
| Kartal Pir Sultan Abdal Kültür Derneği ve Cem Evi | Maltepe, Turkey |  | `osm:w1006734498` | [map](https://www.openstreetmap.org/way/1006734498) |
| Körfez Cemevi | Derince, Turkey |  | `osm:w1304416506` | [map](https://www.openstreetmap.org/way/1304416506) |
| Çatalca Cemevi | Büyükçekmece, Turkey |  | `osm:w1415337782` | [map](https://www.openstreetmap.org/way/1415337782) |
| Burhani / Bohri Masjid | دبي, United Arab Emirates |  | `osm:w334192797` | [map](https://www.openstreetmap.org/way/334192797) |
| Burhani Masjid Sharjah | Sharjah, United Arab Emirates |  | `osm:w503617072` | [map](https://www.openstreetmap.org/way/503617072) |
| Saifee Masjid | Sharjah, United Arab Emirates |  | `osm:n8512414193` | [map](https://www.openstreetmap.org/node/8512414193) |
| Alevi Cultural Centre | Newport, United Kingdom | http://www.alevinet.org/SAP.aspx?pid=About_en-GB | `osm:n9173321868` | [map](https://www.openstreetmap.org/node/9173321868) |
| Anjuman-e-Saifee | Leicester, United Kingdom |  | `osm:w566466566` | [map](https://www.openstreetmap.org/way/566466566) |
| Ismaili Centre | City of Westminster, United Kingdom | https://the.ismaili/london/about-london | `osm:r15470561` | [map](https://www.openstreetmap.org/relation/15470561) |
| Ismaili Jamaat Khana | Leicester, United Kingdom |  | `osm:w564111394` | [map](https://www.openstreetmap.org/way/564111394) |
| Peterborough Jamatkhana | Peterborough, United Kingdom |  | `osm:w1272760799` | [map](https://www.openstreetmap.org/way/1272760799) |
| Peterborough Jamatkhana | Peterborough, United Kingdom |  | `osm:w1273926905` | [map](https://www.openstreetmap.org/way/1273926905) |
| Swindon Ismaili Jamatkhana | Swindon, United Kingdom |  | `osm:w1111094433` | [map](https://www.openstreetmap.org/way/1111094433) |
| Ismaili Community Center and Jamatkhana | Milwaukee, United States |  | `osm:w661502991` | [map](https://www.openstreetmap.org/way/661502991) |
| Ismaili Jamat Khana | Scottdale, United States |  | `osm:w51291649` | [map](https://www.openstreetmap.org/way/51291649) |
| Ismaili Jamatkhana | Tampa, United States |  | `osm:n10914246692` | [map](https://www.openstreetmap.org/node/10914246692) |
| Ismaili Jamatkhana | Cedar Park, United States |  | `osm:n13097142249` | [map](https://www.openstreetmap.org/node/13097142249) |
| Ismaili Jamatkhana | Chicago, United States |  | `osm:w210395773` | [map](https://www.openstreetmap.org/way/210395773) |
| Ismaili Jamatkhana | College Station, United States |  | `osm:w416819360` | [map](https://www.openstreetmap.org/way/416819360) |
| Ismaili Jamatkhana | Plano, United States |  | `osm:w665708231` | [map](https://www.openstreetmap.org/way/665708231) |
| Ismaili Jamatkhana - Atlanta South | South Fulton, United States |  | `osm:w1377810624` | [map](https://www.openstreetmap.org/way/1377810624) |
| Ismaili Jamatkhana - Austin Downtown | Austin, United States |  | `osm:n14350817281` | [map](https://www.openstreetmap.org/node/14350817281) |
| Ismaili Jamatkhana Center | Glenview, United States | https://the.ismaili/us/en/news/jamatkhana-glenview | `osm:w821661948` | [map](https://www.openstreetmap.org/way/821661948) |
| Ismaili Jamatkhana and Center - Harvest Green | Richmond, United States |  | `osm:w1219421575` | [map](https://www.openstreetmap.org/way/1219421575) |
| Jamatkhana | Collierville, United States |  | `osm:n4944717508` | [map](https://www.openstreetmap.org/node/4944717508) |
| Knoxville Jamatkhana | Knoxville, United States |  | `osm:w626683128` | [map](https://www.openstreetmap.org/way/626683128) |
| Masjid E Mohammedi | Houston, United States | https://www.houstonjamaat.com/ | `osm:n5248219007` | [map](https://www.openstreetmap.org/node/5248219007) |
| Santa Clara Valley Jamatkhana | Milpitas, United States |  | `osm:n13987459148` | [map](https://www.openstreetmap.org/node/13987459148) |
