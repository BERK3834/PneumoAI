"""Independent CSV/manifest checks; does not claim a new image pixel audit."""
import csv
import json
import math
from html.parser import HTMLParser
from pathlib import Path

BASE = Path('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar')
OUT = BASE / 'v2_1_20261211'


def rows(path):
    with path.open(encoding='utf-8-sig', newline='') as stream:
        return list(csv.DictReader(stream))


def truth(value):
    return str(value).lower() in ('1', 'true')


def verify():
    summary = json.loads((OUT / 'summary.json').read_text(encoding='utf-8-sig'))
    assert (OUT / 'STATUS.txt').read_text().startswith('COMPLETED')
    manifest = rows(BASE / 'v1_kendim/manifest.csv')
    frozen = rows(BASE / 'v2_kendim_20261205_153639_v2/manifest_input.csv')
    assert manifest == frozen
    accepted = [r for r in manifest if r['Status'] == 'ok']
    assert len(accepted) == summary['Accepted'] == summary['SourcePixelHashesVerified'] == 5377
    assert summary['ExistingPNGPathsChecked'] == 16131
    assert summary['GeneratedPNGs'] == summary['AutomaticExclusions'] == summary['HumanPairsReviewed'] == 0
    assert not summary['ModelTrained'] and not summary['DetailedEvaluationCapped']
    assert not summary['PNGPixelsRevalidated'] and summary['SplitPreserved']
    tests = [r for r in manifest if r['OriginalSplit'] == 'test']
    corrected = rows(OUT / 'original_test_manifest.csv')
    keys = ('Path', 'Class', 'Split', 'Group', 'PixelHash', 'DHash', 'Status')
    assert len(tests) == len(corrected) == summary['OriginalTest'] == 624
    for old, new in zip(tests, corrected):
        assert all(old[k] == new[k] for k in keys)
        assert len(new['DHash']) == 64 and set(new['DHash']) <= {'0', '1'}
    dedup = rows(OUT / 'deduplicated_test_manifest.csv')
    seen = set()
    expected_dedup = []
    for r in tests:
        if r['PixelHash'] not in seen:
            expected_dedup.append(r)
            seen.add(r['PixelHash'])
    assert len(dedup) == summary['AdditionalDeduplicatedTest'] == 618
    assert [[r[k] for k in keys] for r in dedup] == [[r[k] for k in keys] for r in expected_dedup]
    pairs = rows(OUT / 'detailed_pair_review.csv')
    legacy = rows(BASE / 'v1_1_kendim/similarity_candidates.csv')
    assert summary['DHashCandidates'] == len(legacy) == 653522
    assert summary['ExactPairsExcludedFromNearScoring'] == sum(truth(r['ExactPixelMatch']) for r in legacy) == 6
    expected = {(r['RowA'], r['RowB']) for r in legacy
                if not truth(r['ExactPixelMatch']) and float(r['PHashDistance']) <= 8
                and float(r['HammingDistance']) <= 5}
    actual = {(r['RowA'], r['RowB']) for r in pairs}
    assert actual == expected
    legacy_scores = {(r['RowA'], r['RowB']): r for r in legacy if (r['RowA'], r['RowB']) in expected}
    assert len(actual) == len(pairs) == summary['PHashShortlisted'] == summary['DetailedPairsEvaluated'] == 3754
    high = cross_high = undefined = 0
    for r in pairs:
        previous = legacy_scores[(r['RowA'], r['RowB'])]
        assert float(r['DHashDistance']) == float(previous['HammingDistance'])
        assert float(r['PHashDistance']) == float(previous['PHashDistance'])
        a, b = manifest[int(r['RowA']) - 1], manifest[int(r['RowB']) - 1]
        assert a['Path'] == r['PathA'] and b['Path'] == r['PathB']
        assert a['Split'] == r['SplitA'] and b['Split'] == r['SplitB']
        assert a['PixelHash'] != b['PixelHash']
        ssim, ncc = float(r['SSIM']), float(r['NCC'])
        assert math.isfinite(ssim) and -1.000001 <= ssim <= 1.000001
        defined = truth(r['NCCDefined'])
        assert (math.isfinite(ncc) and -1.000001 <= ncc <= 1.000001) if defined else math.isnan(ncc)
        is_high = ssim >= .9 and ncc >= .9
        assert truth(r['HighSimilarity']) == is_high
        assert truth(r['ManualReviewRequired']) == (is_high or not defined)
        assert truth(r['CrossSplit']) == (a['Split'] != b['Split'])
        assert not truth(r['HumanReviewed'])
        high += is_high
        cross_high += is_high and truth(r['CrossSplit'])
        undefined += not defined
    assert high == summary['HighSimilarityPairs']
    assert cross_high == summary['HighSimilarityCrossSplitPairs']
    assert undefined == summary['UndefinedNCCPairs']
    assert len(rows(OUT / 'manual_review_candidates.csv')) == high + undefined
    preview = rows(OUT / 'preview_index.csv')
    assert len(preview) == 10
    assert all((OUT / r['PreviewFile']).is_file() for r in preview)
    class Images(HTMLParser):
        def __init__(self):
            super().__init__()
            self.sources = []
        def handle_starttag(self, tag, attrs):
            if tag == 'img':
                self.sources.append(dict(attrs)['src'])
    parser = Images()
    parser.feed((OUT / 'V21_GORSEL_RAPOR.html').read_text(encoding='utf-8'))
    assert parser.sources == [r['PreviewFile'] for r in preview]
    result = dict(Passed=True, ManifestRows=len(manifest), Accepted=len(accepted),
                  CorrectedTestDHashRows=len(corrected), DetailedPairs=len(pairs),
                  SameShortlistAsV11=True, HighSimilarityPairs=high,
                  HighSimilarityCrossSplitPairs=cross_high, PreviewFiles=len(preview),
                  Limitation='CSV/identity verification, not a second pixel audit or human duplicate judgement.')
    evidence = Path(__file__).parent / 'v21_independent_verification_20261211.json'
    evidence.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    verify()
