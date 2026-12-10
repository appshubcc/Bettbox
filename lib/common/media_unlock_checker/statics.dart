part of '../media_unlock_checker.dart';

const _timeout = Duration(seconds: 5);

const _openaiUnsupportedRegions = {
  'CN',
  'HK',
  'MO',
  'RU',
  'IR',
  'KP',
  'SY',
  'CU',
  'VE',
  'BY',
  'AF',
  'SS',
  'YE',
  'ZW',
  'MM',
  'SD',
  'SO',
  'CF',
};

const _claudeUnsupportedRegions = {
  'CN',
  'HK',
  'MO',
  'RU',
  'IR',
  'KP',
  'SY',
  'CU',
  'BY',
  'VN',
  'TR',
  'AF',
  'SS',
  'YE',
  'ZW',
  'MM',
  'SD',
  'SO',
  'CF',
  'VE',
};

const _geminiUnsupportedRegions = {
  'CN',
  'CHN',
  'RU',
  'RUS',
  'BY',
  'BLR',
  'IR',
  'IRN',
  'KP',
  'PRK',
  'SY',
  'SYR',
  'CU',
  'CUB',
  'VE',
  'VEN',
  'MM',
  'MMR',
  'SD',
  'SDN',
  'AF',
  'AFG',
  'SS',
  'SSD',
  'YE',
  'YEM',
  'ZW',
  'ZWE',
};

const _telegramDcHost = '91.108.56.100';

const _telegramDcPort = 80;
