const localProfileId = 'local-nodes';

String localProfileRegion(String languageCode, String? countryCode) =>
    switch ((languageCode, countryCode)) {
      ('ru', _) => 'ru',
      ('fa', _) => 'ir',
      (_, 'RU') => 'ru',
      (_, 'IR') => 'ir',
      _ => 'cn',
    };

String localProfileTemplate({
  required String region,
  required String selectGroup,
  required String autoGroup,
}) {
  final domain = region == 'cn' ? 'cn' : 'category-$region';
  return '''
proxy-groups:
  - name: $selectGroup
    type: select
    proxies:
      - $autoGroup
    include-all: true
  - name: $autoGroup
    type: url-test
    include-all: true
    url: https://www.gstatic.com/generate_204
    interval: 300

rule-providers:
  $region:
    type: http
    format: mrs
    behavior: domain
    interval: 86400
    url: https://cdn.jsdelivr.net/gh/appshubcc/bett-rules@meta/geo/geosite/$domain.mrs
    path: ./ruleset/$domain.mrs
    path-in-bundle: geo/geosite/$domain.mrs
  ${region}_ip:
    type: http
    format: mrs
    behavior: ipcidr
    interval: 86400
    url: https://cdn.jsdelivr.net/gh/appshubcc/bett-rules@meta/geo/geoip/$region.mrs
    path: ./ruleset/${region}_ip.mrs
    path-in-bundle: geo/geoip/$region.mrs

rules:
  - GEOIP,private,DIRECT,no-resolve
  - RULE-SET,$region,DIRECT
  - RULE-SET,${region}_ip,DIRECT
  - MATCH,$selectGroup
''';
}
