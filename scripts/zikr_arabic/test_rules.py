#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Words the normalization and silah rules have got wrong before.

  python3 -I scripts/zikr_arabic/test_rules.py
"""
import sys, unittest
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from corpus import normalize_source
from silah import apply_to_text
from vowelgap import is_wasl_perfect, takes_no_fatha


class Normalize(unittest.TestCase):
    def check(self, before, after):
        self.assertEqual(normalize_source(before)[0], after)
        self.assertEqual(normalize_source(after)[0], after, 'not stable on a second run')

    def test_article_before_a_hamza_takes_a_sukun(self):
        self.check('ٱلأَرْضِ', 'الْاَرْضِ')
        self.check('وَٱلإِيمَانِ', 'وَالْاِيمَانِ')
        self.check('بِٱلأُخُوَّةِ', 'بِالْاُخُوَّةِ')
        self.check('ٱلاَرْضِ', 'الْاَرْضِ')
        self.check('وَٱلأَخُ', 'وَالْاَخُ')
        self.check('الاَْوَّلُ', 'الْاَوَّلُ')

    def test_article_before_a_joining_alif_takes_a_kasra(self):
        self.check('وَٱلاِغْتِبَاطَ', 'وَالِاغْتِبَاطَ')
        self.check('ٱلإِهْتِمَامِ', 'الِاهْتِمَامِ')
        self.check('ٱلٱِسْتِقْلاَلِ', 'الِاسْتِقْلَالِ')
        self.check('ٱلإِنْطِمَاسِ', 'الِانْطِمَاسِ')
        self.check('بِٱلاِسْمِ', 'بِالِاسْمِ')
        self.check('الْاِسْتِغْفَارَ', 'الِاسْتِغْفَارَ')
        self.check('لِلْاِسْتِغْفَارِ', 'لِلِاسْتِغْفَارِ')
        self.check('وَالْاِعْتِدَاۤءِ', 'وَالِاعْتِدَاۤءِ')
        self.check('وَالْاِتِّبَاعُ', 'وَالِاتِّبَاعُ')
        self.check('الْاِثْنَيْنِ', 'الِاثْنَيْنِ')
        self.check('الْاِيمَانِ', 'الْاِيمَانِ')
        self.check('الْاِنْجِيْلِ', 'الْاِنْجِيْلِ')
        self.check('الْاِقْتَارِ', 'الْاِقْتَارِ')
        self.check('الْاِتْيَانَ', 'الْاِتْيَانَ')
        self.check('ٱلإِنْعَامِ', 'الْاِنْعَامِ')
        self.check('وَٱلإِنْسِ', 'وَالْاِنْسِ')
        self.check('ٱلإِسْلاَمِ', 'الْاِسْلَامِ')
        self.check('ٱلأَنْبِيَاءِ', 'الْاَنْبِيَاءِ')

    def test_article_sukun_typed_on_its_alif(self):
        self.check('وَاْلاِنْسِ', 'وَالْاِنْسِ')
        self.check('اْلَاسْبَابِ', 'الْاَسْبَابِ')
        self.check('اْلاِعْتِرَافِ', 'الِاعْتِرَافِ')
        self.check('وَاْلمُؤْمِنَاتِ', 'وَالْمُؤْمِنَاتِ')
        self.check('مَاْلُوهٍ', 'مَاْلُوهٍ')

    def test_other_prefixes_and_letterforms(self):
        self.check('لِلأَرْضِ', 'لِلْاَرْضِ')
        self.check('وَبِالاَسْمَاءِ', 'وَبِالْاَسْمَاءِ')
        self.check('الاَیَّامِ', 'الْاَیَّامِ')
        self.check('لِلَّهِ', 'لِلَّهِ')

    def test_lam_alif_that_is_not_the_article(self):
        self.check('وَلاَ', 'وَلَا')
        self.check('إِلاَّ', 'اِلَّا')
        self.check('ٱلسَّلاَمُ', 'السَّلَامُ')
        self.check('بِرِسَالاَتِكَ', 'بِرِسَالَاتِكَ')
        self.check('مُوَالاَتِي', 'مُوَالَاتِي')
        self.check('وَالاَهُمْ', 'وَالَاهُمْ')
        self.check('وَالاَهُ', 'وَالَاهُ')
        self.check('اَلاَ', 'اَلَا')

    def test_lam_with_no_vowel_before_a_hamza_is_left_for_a_human(self):
        self.check('لأَمْرِكُمْ', 'لأَمْرِكُمْ')
        self.check('وَلإِخْوَانِي', 'وَلإِخْوَانِي')
        self.check('لِأَمْرِكُمْ', 'لِاَمْرِكُمْ')
        self.check('الأنوار', 'الأنوار')

    def test_repeated_and_contradictory_marks(self):
        self.check('إِِلاَّ', 'اِلَّا')
        self.check('لاََ', 'لَا')
        self.check('فَضْلاًَ', 'فَضْلاً')


class Silah(unittest.TestCase):
    def test_marks_the_pronoun(self):
        self.assertEqual(apply_to_text('بِهِ مِنْ لَهُ وَ'), 'بِهٖ مِنْ لَهٗ وَ')

    def test_root_ha_is_not_a_pronoun(self):
        for word in ('تَتَشَابَهُ', 'يَجْبَهُ', 'يَفْقَهُ', 'فَيُنَبِّهُ'):
            self.assertEqual(apply_to_text(word + ' مِنْ'), word + ' مِنْ')

    def test_only_where_the_rule_applies(self):
        self.assertEqual(apply_to_text('لَهُ وَلَهُمْ'), 'لَهٗ وَلَهُمْ')
        self.assertEqual(apply_to_text('لَهُ مَا\nلَهُ الْمُلْكُ'),
                         'لَهٗ مَا\nلَهُ الْمُلْكُ')


class InitialAlif(unittest.TestCase):
    def test_a_joining_perfect_is_never_given_a_fatha(self):
        for word in ('اكْتَسَبْتُ', 'اكْتَسَبْتُهٗ', 'اتَّكَلْتُ', 'اغْتَبْتُهٗ', 'اعْتَصَمْتُ',
                     'انْبَسَطَتْ', 'اسْتَغْفَرْتُ', 'ارْعَوَیْتُ', 'اقْبَلْ', 'ارْجِعِ'):
            self.assertTrue(takes_no_fatha(word), word)

    def test_a_real_hamza_still_is(self):
        for word in ('اَنْزَلَ', 'اَنْكَرَكَ', 'اَنْفَقَتْ', 'اَنْطَقَنِيْ', 'اَنْقَذَنَا', 'اَنْزَلَهٗ',
                     'اسْالُكَ', 'اكْبَرُ', 'اقْرَرْتَ', 'اكْتَسِبُ', 'اتَّكِلُ', 'ارْحَمَ', 'اَمْتَعَ', 'اصْلِحْ',
                     'ارْضِهِ', 'اهْلِهِ', 'اهْلِكِ'):
            self.assertFalse(takes_no_fatha(word) or is_wasl_perfect(word), word)


if __name__ == '__main__':
    unittest.main()
