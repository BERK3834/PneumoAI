# PneumoAI project instructions

## Latest scope — 11 December 2026, V3 delivered

- User asked for the next version and only two remaining stages. V3 now combines
  preflight, pilot/full training, validation selection, locked test evaluation,
  model persistence and single-image prediction. V4 combines the desktop UI,
  explanations, integration tests and final delivery (former V5 merged into V4).
- Source Kaggle_UcSinif/v3_egitim; desktop Desktop/PneumoAI_TEST/V3_GUNCEL;
  ZIP PneumoAI_Kaggle_V3_20261211.zip. 38 files, archive and desktop hashes verified.
- Synthetic actual CPU trainnet integration passed; not a trained pneumonia model.
  Real V2/V2.1 preflight passed data checks but pretrained ResNet-18/50 support
  packages are NOT installed (actual load attempts failed). Parallel Computing
  Toolbox also absent. Real ResNet/GPU training remains unverified. User performs
  necessary manual installs using KURULUM_TR.md; no UI takeover or paid trials.
- Production refuses missing weights rather than silently using random weights.
  Pilot never reads test pixels; full chooses on validation macro-F1 before test.
  Selected model contains explicit Normal/Bacterial/Viral order and preprocessing
  hashes. All parameters fine-tuned; no separate head-freeze phase in this release.
- Existing V2/V2.1 and raw data preserved. Current review input is
  Desktop/PneumoAI_Ciktilar/v2_1_kendim_20261211_185930.
- New user request authorizes V3 development and relevant verification; earlier
  historical instructions to stop before V3 no longer describe current scope.
  Read the latest report; do not claim real training completed or V4 implemented.

## Current scope (1 December 2026)

- User selected Kaggle paultimothymooney/chest-xray-pneumonia for three output classes:
  Normal, Bacterial, Viral (pneumonia subtypes parsed from original filenames).
- New series lives under PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif.
- Deliver only new v1 data audit/split and v2 preprocessing now. Wait for user's real-data
  checks before implementing new v3-v5. Preserve all old Epic releases and data.
- Update 2 December: root-discovery bug reproduced and fixed. Synthetic MATLAB tests
  passed (exit 0) for v1 source and v2 desktop package. Static mlint and ZIP integrity
  checks also passed. On 2 December the filename suffix regression and shared tests passed;
  corrected real V1 run completed with exit 0: 5856 raw, 5377 accepted, 479 excluded.
  Original 624 test rows preserved. ReviewRequired remains true: filename groups are not
  verified patient IDs and dHash candidates are not confirmed duplicates. V2 real preprocessing completed 5 December: 5377 sources / 16131 PNGs, frozen V1 split. See latest continuation and report.

Follow the user's general safety and development rules from the conversation.

## Update 11 December 2026 — V2.1 delivered

- User explicitly requested V2.1. New source: Kaggle_UcSinif/v2_1_hazirlik.
  Desktop code: C:/Users/ASUS/Desktop/PneumoAI_TEST/V2_1_GUNCEL.
- MATLAB synthetic tests, real run_v21 and final environment check passed (exit 0).
  Real output: C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_20261211.
  5377 accepted source pixel hashes verified; all 3754 non-exact pHash shortlisted
  pairs scored; 624/618 test membership preserved. High-similarity pairs 0 at the
  exploratory thresholds, human-reviewed pairs 0; not evidence of no duplicates.
- Disk guard is in the NEW package's run_v2. Old V2_GUNCEL is unchanged. V2.1
  reuses v2_kendim_20261205_153639_v2; no large PNG dataset copy or new training.
- Legacy V1.1 test CSV dHash lost precision through numeric export. V2.1 compares
  stable SHA-256 identity, strictly validates original V1/V2 dHash and writes
  corrected text dHash test CSVs. Never trust legacy V1.1 numeric dHash as identity.
- Deep Learning and Image Processing Toolbox installed. Parallel Computing
  Toolbox license test succeeds but product is not installed; MATLAB GPU count
  remains unmeasured. Windows reports RTX 4060 Laptop GPU. ResNet function exists
  but weights were not loaded and ResNet addon inventory is empty. No installation.
- Next: user review of V2.1, then V3 environment preparation/pilot if requested.
  Preserve patient/group uncertainty, 2802 quality flags and transform limitations.
  Synthetic 3-degree rotation missed the thresholds; no exhaustive duplicate claim.
  ZIP and desktop SHA/CRC checks passed; see V21_TEKNIK_RAPOR_TR.md and latest reports.

## User reporting requirement (2 December 2026)

- After every meaningful project operation (change, test run, review, release), record
  the work in `PneumoAI_Surumler/v04_derin_ogrenme/PROJE_RAPORLARI`.
- Read `TUM_SUREC_VE_GUNCEL_DURUM_TR.md` and `SON_ISLEM_RAPORU_TR.md` on continuation.
- Use `Rapora-Ekle.ps1 -KayitDosyasi <UTF-8 JSON>`; required keys are Id, Tarih,
  Baslik, Yapilan, Dogrulama, AcikKalan, SonrakiAdim, DurumOzeti. Use a new,
  chronologically increasing YYYYMMDD_NNN_name Id. Do not overwrite old event records.
- The script refreshes both overview/latest reports and retains event history.
  Record actual evidence and distinguish proposed work, executed work, and limitations.
  Update PROJE_TEMELI_TR.md when verified facts or plans change, then add the event.
- Update DEVAM_NOKTASI_TR.md as well. These are explicit reporting steps, not a
  background watcher; do not claim automatic recording of arbitrary manual MATLAB runs.
- User plans to check V1.1 on 3 December 2026 before continuing V2. No training
  is authorized now. CNN/ResNet-18 is a proposed main candidate; SVM is an optional
  comparison, not a trained or finally selected model.

## User preference: economical work without screen takeover

- Do not use browser/computer/native-app UI automation, CUA, screenshots or desktop clicking for this project unless the user explicitly requests it again.
- Prefer narrow filesystem reads, scripts, MATLAB -batch, and existing documented APIs. Do not open the MATLAB desktop for checks that can run in batch.
- For a necessary manual installation/login/dialog step, give the user short numbered instructions and wait for their result. Do not ask for passwords, tokens or account secrets.
- Use concise progress updates. Avoid dumping large UI trees, full logs or repeated unchanged status.
- Do not purchase software or start trials/subscriptions. Install only explicitly authorized tools available without additional cost under the user's license or genuinely free tools.

## Continuity and versions

- Read PneumoAI_Surumler/DEVAM_NOKTASI_TR.md before continuing work.
- Preserve v01, v02, v03 and their ZIP files. Continue new work only in v04_derin_ogrenme and new named output directories.
- Keep shared raw/preprocessed data; do not duplicate large datasets into each release.
- Update the continuation file with actual completed checks, incomplete steps and exact output locations before handing back.
- v04 is currently incomplete. Do not describe copied v03 model/training/UI code as trained CNN functionality.
- Do not invent a third disease label. Existing Epic Chittagong V6 has Normal/Pneumonia labels only.
- Three preprocessing methods are not three diagnostic classes. The recommended continuation is a controlled comparison of baseline, CLAHE and CLAHE+Gaussian using the same CNN and split. This is a recommendation, not a confirmed three-class dataset change.
- Preserve original test membership. Select models on validation, report prior reuse of this test set in v03, and avoid tuning to its results.

## Latest user clarification, 11 December 2026
11 Aralık hedef güncellemesi: Ana teslim çalışan üç sınıflı MATLAB derin öğrenme uygulamasıdır. ResNet-50 ana geliştirme adayı, ResNet-18 hafif referans; nihai model validation ile seçilecek. Güncel plan PROJE_RAPORLARI/UYGULAMA_VE_RESNET_PLANI_20261211_TR.md önceki yalnız ResNet-18 başlangıç planını günceller. Mevcut V2.1 paketi değişmedi; eğitim başlatılmadı.

## Technical explanation requirement — 11 December 2026
- User requires defensible mechanics, rationale and feasibility for every project decision. Maintain PROJE_RAPORLARI/TEKNIK_GEREKCE_VE_SAVUNMA_REHBERI_TR.md when algorithms, parameters, models or evaluations change; refresh its HTML reading copy.
- Expand technical acronyms with English full name and Turkish meaning at first use in each independently readable section/table/slide; prefer plain Turkish thereafter. Explain symbols and units.
- For each decision record operation, mechanism, exact code/default parameters, reason, alternatives, risks, validation method, measured evidence and status (implemented/planned/verified/limitation).
- Do not retrofit untested choices as proven optimal. Keep square zero padding separate from Gaussian replicate boundary padding and from network-layer padding. Preserve completed release ZIPs; documentation changes do not imply code changes or rerun tests.
- Keep the working three-class MATLAB application the primary deliverable. Optional segmentation or extra models must not obscure feasibility or be presented as implemented.
