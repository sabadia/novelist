# Changelog

## [1.5.1](https://github.com/sabadia/novelist/compare/v1.5.0...v1.5.1) (2026-12-18)


### Documentation

* **integrations:** the novelist skill says what to do with no tools, long tool names and a floor refusal ([#412](https://github.com/sabadia/novelist/issues/412)) ([b337e5f](https://github.com/sabadia/novelist/commit/b337e5f078ff23c28fd062267881b0cab7ff6cd4e9850cb3e637427ee0970fba))

## [1.5.0](https://github.com/sabadia/novelist/compare/v1.4.0...v1.5.0) (2026-12-18)


### Features

* **api:** the safety classifier checks an outside agent's commit to an explicit novel ([#410](https://github.com/sabadia/novelist/issues/410)) ([dee96a8](https://github.com/sabadia/novelist/commit/dee96a89c340563e6fdb65c167ae504aa72db9feea084ce4ee3db806b9e7c317))
* **mcp:** OAuth sign-in for the web connectors of claude.ai and ChatGPT ([#411](https://github.com/sabadia/novelist/issues/411)) ([0df6de9](https://github.com/sabadia/novelist/commit/0df6de9b313e909f06926d75ab160c399b3f3ad7f1c3bcb55f76a5a73d26c14f))


### Documentation

* **guide:** Hermes Agent setup checked against a live run ([#408](https://github.com/sabadia/novelist/issues/408)) ([e848f96](https://github.com/sabadia/novelist/commit/e848f96832ca494115bd599d30773999d794c4c14efa9a11dcc61bcaa390ccd2))

## [1.4.0](https://github.com/sabadia/novelist/compare/v1.3.1...v1.4.0) (2026-12-18)


### Features

* **api:** agent tokens and the internal-agent boundary ([#394](https://github.com/sabadia/novelist/issues/394)) ([2f63e25](https://github.com/sabadia/novelist/commit/2f63e253680929ff2456fe544d12d590b903b4bb2b2b42355ea257b0c785c56d))
* **api:** the agent workspace, for an outside LLM agent to do the roles itself ([#396](https://github.com/sabadia/novelist/issues/396)) ([156ee0f](https://github.com/sabadia/novelist/commit/156ee0f74848582e66773fdba22266cb4bc2a836e819919d7f8a905b20813474))
* **mcp:** the MCP server, over standard input and output and at /mcp ([#398](https://github.com/sabadia/novelist/issues/398)) ([464447a](https://github.com/sabadia/novelist/commit/464447a5417cc3d5a76666326457ed0256891a4b04ecc72a6c04011a7ac1c1ff))


### Bug Fixes

* **memory:** an edit retracts a fact a later scene closed, and a re-stated fact stops where the next begins ([#401](https://github.com/sabadia/novelist/issues/401)) ([361f4ec](https://github.com/sabadia/novelist/commit/361f4ec042681bbb45279422017515ede30edec085763ddc237ae5c6b10db8cd))


### Documentation

* **integrations:** the novelist skill, a Claude Code plugin and setup for each agent ([#400](https://github.com/sabadia/novelist/issues/400)) ([5caf5d8](https://github.com/sabadia/novelist/commit/5caf5d8c725ffba618f6fd6fd359b5828f19cfabffce57ed82f0697bbb3be6f0))
* mention the app in the package, site and module descriptions ([#387](https://github.com/sabadia/novelist/issues/387)) ([525cdb9](https://github.com/sabadia/novelist/commit/525cdb9d98f613073fb9f53849e9f63aca57f1dee39ba7f533cf280f4322a787))

## [1.3.1](https://github.com/sabadia/novelist/compare/v1.3.0...v1.3.1) (2026-12-17)


### Bug Fixes

* **app:** open in English when the device's language is not one the app has ([#383](https://github.com/sabadia/novelist/issues/383)) ([044c607](https://github.com/sabadia/novelist/commit/044c6075e3331ba369d968c94e7dbee2c32c10949b13682b60fba8fe0d72f550))
* **app:** reach and press every control from the keyboard ([#379](https://github.com/sabadia/novelist/issues/379)) ([34bf731](https://github.com/sabadia/novelist/commit/34bf7313c50eac9463d53acb0a062911aafdd825546226355ae546ccf07dc8cc))
* **ci:** the Android job of a release no longer fails on SIGPIPE, and the apps can be rebuilt alone ([#376](https://github.com/sabadia/novelist/issues/376)) ([b6f5812](https://github.com/sabadia/novelist/commit/b6f5812fcb172bbfa894b33c9fe0e2cc55c35b38cf5f1a04bb51cf1b0492440b))
* **ci:** verify the APK signature with the newest apksigner only ([#378](https://github.com/sabadia/novelist/issues/378)) ([ddfdf91](https://github.com/sabadia/novelist/commit/ddfdf91948332dc34c73d55d717f70fc595286b0ec56792e2c62687693c9751b))


### Documentation

* a complete, current documentation set, fact-checked by two independent reviewers ([#385](https://github.com/sabadia/novelist/issues/385)) ([979457b](https://github.com/sabadia/novelist/commit/979457bd1e17612be26f44f2ee1f9ae89a1583e4e5e253b2c6a40a22fd8ae546))
* **app:** say what 1.3.0 shipped and what is still unchecked ([#380](https://github.com/sabadia/novelist/issues/380)) ([6f8cb02](https://github.com/sabadia/novelist/commit/6f8cb023be7254944f7371f6b4a9c60bdf08cfbf93ed8d7f963c092bddc8e19a))
* say that CI guards the REST contract, not the command line ([#386](https://github.com/sabadia/novelist/issues/386)) ([88e73e9](https://github.com/sabadia/novelist/commit/88e73e9b17bdd6baf486007c3b6dacf394b838008a8f61371f32c8e4166a6360))

## [1.3.0](https://github.com/sabadia/novelist/compare/v1.2.0...v1.3.0) (2026-12-17)


### Features

* **workflow:** show open plot threads to the writer ([#374](https://github.com/sabadia/novelist/issues/374)) ([ff9a34b](https://github.com/sabadia/novelist/commit/ff9a34be70134fe5d24090c41949048440465c051f8d13600f70de7b8a363397))
* **workflows:** log the register counts of a draft rejected as faded ([#366](https://github.com/sabadia/novelist/issues/366)) ([9975a95](https://github.com/sabadia/novelist/commit/9975a95a2905ab281ea9ca83c9f7c624731e4d3a95c48c853362e766d6765e9c))


### Bug Fixes

* **app:** every screen fits a phone with text at 150 and 200 percent ([#367](https://github.com/sabadia/novelist/issues/367)) ([555259c](https://github.com/sabadia/novelist/commit/555259c98add7319b4adaec55ca74f958b1138f6919fb5f19b07976bae5ffc7f))
* **app:** name every icon button and make error colours readable, with guideline tests on every screen ([#369](https://github.com/sabadia/novelist/issues/369)) ([b14f4ac](https://github.com/sabadia/novelist/commit/b14f4accb7b204643c4347942f1861ba5381ee8f3e2ec83d4813c767c2cfd794))
* **validation:** ask before treating a dead character as on stage ([#375](https://github.com/sabadia/novelist/issues/375)) ([7ec0b7b](https://github.com/sabadia/novelist/commit/7ec0b7b978b98ecbc6004be43386500e903eeae32e4c3acb7c0b4763c6553cc8))


### Documentation

* **app:** using, building and releasing the app, fact-checked by an independent reviewer ([#373](https://github.com/sabadia/novelist/issues/373)) ([f817c0f](https://github.com/sabadia/novelist/commit/f817c0f3e42244bc9b2d00fffeaac19b8c8cdc654f8a8eacffdd96d62bdd58fa))

## [1.2.0](https://github.com/sabadia/novelist/compare/v1.1.0...v1.2.0) (2026-12-17)


### Features

* **api:** provider connections with sealed, write-only keys and an audit trail ([#351](https://github.com/sabadia/novelist/issues/351)) ([a1c60a2](https://github.com/sabadia/novelist/commit/a1c60a25c0691ee14de47d89ee78f5142f1a489c81ce70fe63cc450c082d7865))
* **api:** save, check and import the model configuration and the system limits ([#355](https://github.com/sabadia/novelist/issues/355)) ([d489cea](https://github.com/sabadia/novelist/commit/d489cea3cfd1fe79a9eee7c7456b31bb8c6da6b586a04a821bc690b607b24452))
* **app:** administration: model tiers, embedding, classifier and limits ([#358](https://github.com/sabadia/novelist/issues/358)) ([262c24d](https://github.com/sabadia/novelist/commit/262c24d9a310b4a0adaa502b04d3a7a600d19daec6134414ad186029779f51e2))
* **app:** administration: provider connections, keys and the change log ([#356](https://github.com/sabadia/novelist/issues/356)) ([19ab042](https://github.com/sabadia/novelist/commit/19ab042933c7c0057c402edcfecd72b532243fe36fdb9e34f7a3d170029e94a5))
* **app:** administration: tokens, grants, pairing and consent ([#354](https://github.com/sabadia/novelist/issues/354)) ([78b9586](https://github.com/sabadia/novelist/commit/78b9586264c252280be68513760a8deac494ca445a945f5eb22299e7b1a24bb6))
* **app:** administration: worker and configuration status, with a banner for the owner ([#360](https://github.com/sabadia/novelist/issues/360)) ([136d416](https://github.com/sabadia/novelist/commit/136d416d0b40612726fff82475058d848e5f3d5a57d3d411b5ef9f350cf55f4a))
* **app:** explicit fiction: content settings, 18+ confirmation, heat and plain refusals ([#361](https://github.com/sabadia/novelist/issues/361)) ([050cc09](https://github.com/sabadia/novelist/commit/050cc09a419829063b2d3eb07fe68c6b6b55ad90d694b67d5800d9a9c130574c))
* **llm:** a model without tool calling returns prompted JSON ([#350](https://github.com/sabadia/novelist/issues/350)) ([2a37ca9](https://github.com/sabadia/novelist/commit/2a37ca9cde6b35ab11052db95e4c10bed36c33dcdaf98aad80f54a649bed894d))
* **worker:** run the saved model configuration, rebuilt between jobs ([#357](https://github.com/sabadia/novelist/issues/357)) ([cf94ca5](https://github.com/sabadia/novelist/commit/cf94ca579298f870f3af146dc37b23ba2521aa11fffa2938f1bfc66e7925c998))


### Bug Fixes

* **app:** the owner banner is one line, long titles and notes no longer squeeze a phone ([#363](https://github.com/sabadia/novelist/issues/363)) ([3e932c7](https://github.com/sabadia/novelist/commit/3e932c7a2c126123f3de6f3e310ed5d2b6dab5f894ec4eef46a2a1efa58e9c26))


### Documentation

* **adult:** what the live pipeline runs showed, and a worker that no longer needs a models file ([#365](https://github.com/sabadia/novelist/issues/365)) ([4d41305](https://github.com/sabadia/novelist/commit/4d413053c15cb9794c35141232944281abc56a47963676d2ed1e36b72d32eedb))

## [1.1.0](https://github.com/sabadia/novelist/compare/v1.0.2...v1.1.0) (2026-12-17)


### Features

* **agents:** genre packs with a private overlay ([#335](https://github.com/sabadia/novelist/issues/335)) ([dc1de18](https://github.com/sabadia/novelist/commit/dc1de185705246b7eea3380cb18a6b8248c866336f830359d369179c7022259d))
* **api:** adult content switch, token consent and CLI parity ([#338](https://github.com/sabadia/novelist/issues/338)) ([6ff2686](https://github.com/sabadia/novelist/commit/6ff268656ac09b3a9ae12c871bdf58f8cbef7ef685353e9d1725f94d4a446019))
* **api:** CORS setting for browser clients ([#271](https://github.com/sabadia/novelist/issues/271)) ([ea5f2f3](https://github.com/sabadia/novelist/commit/ea5f2f3f1f2ec94c94684aba906e78fcf6d58e73a898dabf4a192c9e8917dead))
* **api:** GET /v1/info with version, limits, features and model state ([#272](https://github.com/sabadia/novelist/issues/272)) ([6cb26b6](https://github.com/sabadia/novelist/commit/6cb26b66f489fa19711e8032ef7ed0ebf9f8d77959d5447cc632b6ac75bfe1ed))
* **api:** one-time pairing codes for tokens ([#274](https://github.com/sabadia/novelist/issues/274)) ([23a1e9c](https://github.com/sabadia/novelist/commit/23a1e9c88ec129affeb7ea82c439623d84a16fdfc4a9eb7b5af51b984858bd9f))
* **api:** say which gate a job is waiting at ([#289](https://github.com/sabadia/novelist/issues/289)) ([830a7fc](https://github.com/sabadia/novelist/commit/830a7fc1f4b4b6454fdbacc60d9ccb4591faa65805b0fd49bb9eedaf4722aad0))
* **api:** scene heat in the outline, and adult consent for the operator token ([#347](https://github.com/sabadia/novelist/issues/347)) ([34b0000](https://github.com/sabadia/novelist/commit/34b0000ddc2a13797321d3bea9b9bba5ea09bf6daa5e594d2b3ec60c91546f20))
* **api:** serve the web app from the API image ([#275](https://github.com/sabadia/novelist/issues/275)) ([660807b](https://github.com/sabadia/novelist/commit/660807b8b0062659bb417098ff05cd0a0c4efc321c12e925129a8072c97e5124))
* **api:** show the scene and words a fact's evidence cites ([#308](https://github.com/sabadia/novelist/issues/308)) ([cc9b6af](https://github.com/sabadia/novelist/commit/cc9b6af5c75d5e65f9021cf5a2ae646a943fc7a74558c36211e3d6a703f27ae5))
* **api:** worker heartbeat and status endpoint ([#280](https://github.com/sabadia/novelist/issues/280)) ([58a8e50](https://github.com/sabadia/novelist/commit/58a8e5028b9f069b46af063f0a04098f65ea93fae00eedf4a135cbace21625c5))
* **app:** adaptive shell, command palette, settings, language and the feature map ([#284](https://github.com/sabadia/novelist/issues/284)) ([dff91d9](https://github.com/sabadia/novelist/commit/dff91d97d7decd56ac50dc62bc2113b6fc8767be7a993ca972b4402765042947))
* **app:** branches ([#318](https://github.com/sabadia/novelist/issues/318)) ([4a631f8](https://github.com/sabadia/novelist/commit/4a631f8500b3d5946f77ade2960c70f5f7e08750fe5a98b9faaf1d8f7f4d271b))
* **app:** bundled Inter and Noto Bengali fonts, Bangla fallback, ADR 0011 ([#277](https://github.com/sabadia/novelist/issues/277)) ([1e4df45](https://github.com/sabadia/novelist/commit/1e4df45d4b2b779fdc98ba57ff4f6af4ce527f32e9f25fcbaa07b6552985582e))
* **app:** canon explorer ([#312](https://github.com/sabadia/novelist/issues/312)) ([afa382a](https://github.com/sabadia/novelist/commit/afa382a3518ba84b4f23d306e8384b252a625b46907bd1a4a610e6668adfa092))
* **app:** design system with shadcn_ui, theme modes and accent ([#276](https://github.com/sabadia/novelist/issues/276)) ([2e10c1e](https://github.com/sabadia/novelist/commit/2e10c1e13ea6ac7b4e1dc1d6fdb2b2a4e6c6a992221e9a63e73b3505728f3cd3))
* **app:** exports ([#319](https://github.com/sabadia/novelist/issues/319)) ([486e397](https://github.com/sabadia/novelist/commit/486e397979d8d4630807b7bd8f959df9fa48462b026604fd72a7692af91d1519))
* **app:** Flutter project skeleton, lints and structure ([#270](https://github.com/sabadia/novelist/issues/270)) ([42334b1](https://github.com/sabadia/novelist/commit/42334b16be713d9a713f4693ec2b3e73f598f78290177ff77ee2ddf17ac307ad))
* **app:** follow job events by authorised SSE with resume and polling fallback ([#278](https://github.com/sabadia/novelist/issues/278)) ([a6a1659](https://github.com/sabadia/novelist/commit/a6a165982837125a012b8496c1bf59ea6e0960c5ff95aaca4249ed1fa360e882))
* **app:** generate controls: chapters, mode, pauses and limits ([#300](https://github.com/sabadia/novelist/issues/300)) ([ce7cfff](https://github.com/sabadia/novelist/commit/ce7cfff3af8d2e96ed66cec3b222c855e68b35ff7b71e484a2bf1d6148d7ace1))
* **app:** impact analysis and repair review ([#317](https://github.com/sabadia/novelist/issues/317)) ([4ff4fd6](https://github.com/sabadia/novelist/commit/4ff4fd6fb9a12dceaefa37a2b48379dc6bf1da60ad59657bd74d609d1b0c0a9b))
* **app:** job history beside the job view ([#304](https://github.com/sabadia/novelist/issues/304)) ([c04217b](https://github.com/sabadia/novelist/commit/c04217b712c1403c7ccfdb6d2345800d3e10dbbb3262f2c9b36c243d3bd1f2e3))
* **app:** novels: list, create, brief, delete and the dashboard ([#285](https://github.com/sabadia/novelist/issues/285)) ([2bb54ac](https://github.com/sabadia/novelist/commit/2bb54ac71e2c511d7c512090ef75dbd760694951677b61433e3aca2c123b37c1))
* **app:** outline editing and the reader ([#286](https://github.com/sabadia/novelist/issues/286)) ([1265df7](https://github.com/sabadia/novelist/commit/1265df792c993fcfa2031579d68200304089e7cb6e166ef821fb146517f2bff4))
* **app:** plot threads and foreshadowing ([#306](https://github.com/sabadia/novelist/issues/306)) ([9c67421](https://github.com/sabadia/novelist/commit/9c674212249670da477340f4a7939d1f3ece4a609775adc533cbed4e61a86fc9))
* **app:** scene editor, revisions, diff, conflicts and canon update ([#287](https://github.com/sabadia/novelist/issues/287)) ([e8c61b9](https://github.com/sabadia/novelist/commit/e8c61b9231ee9ac42a4d43327ddf3d56f88ff0a6c6062aa968c5c13c6d7ec9da))
* **app:** servers, sign-in by token or pairing code, and the error system ([#281](https://github.com/sabadia/novelist/issues/281)) ([a4f2cf1](https://github.com/sabadia/novelist/commit/a4f2cf1f6901c6da0efd9f363e564e0dd8a6f6a3d49546841811bb38bcf4da67))
* **app:** setup flow, live job view and approval gates ([#297](https://github.com/sabadia/novelist/issues/297)) ([8a6d9ea](https://github.com/sabadia/novelist/commit/8a6d9eadd36255986acf92dacaabdc15b9b5c2204e65b1b3b17aa2990232e970))
* **app:** spending by role, the novel's cap and model tiers ([#303](https://github.com/sabadia/novelist/issues/303)) ([9166198](https://github.com/sabadia/novelist/commit/91661989941b748a7f645aebda07f1d01015ce3e85870ae6d614e6adf0aac39a))
* **app:** story bible: entries, world rules and arcs ([#305](https://github.com/sabadia/novelist/issues/305)) ([e8a55e9](https://github.com/sabadia/novelist/commit/e8a55e950e2c68fcdf4d76327700677854c683437382b13479bd15c2a1adb8a9))
* **domain:** content profile on a novel ([#329](https://github.com/sabadia/novelist/issues/329)) ([3dcd5c3](https://github.com/sabadia/novelist/commit/3dcd5c381db5aa137ca5ec80408a5b05e4d7ba1b5221b97eee5b8a51014e2e1a))
* **llm:** fail over to the next allowed model when one declines ([#345](https://github.com/sabadia/novelist/issues/345)) ([3f88300](https://github.com/sabadia/novelist/commit/3f88300dc5bd83c80d93d3f1bf8a7504492e95eda4685cb1742eb4c5901abbfb))
* **llm:** meter the safety classifier in the usage ledger ([#346](https://github.com/sabadia/novelist/issues/346)) ([e4e41e9](https://github.com/sabadia/novelist/commit/e4e41e9c054ff609d40154d03a52ac8a10c53031a03ab3bd3d0bece3c5f23587))
* **llm:** route explicit novels only to uncensored models ([#333](https://github.com/sabadia/novelist/issues/333)) ([e02e860](https://github.com/sabadia/novelist/commit/e02e860b56d2dab10b52028cdcea780cab1846f5b284d8e49f8f844d28a67c94))
* **workflows:** fail a heat 3+ scene that does not use the register ([#348](https://github.com/sabadia/novelist/issues/348)) ([14e06bc](https://github.com/sabadia/novelist/commit/14e06bcad6a8f996b7ef7da4069892159868eb1d49bb4610446ea32f7d401f8f))
* **workflows:** hard floor for explicit novels ([#330](https://github.com/sabadia/novelist/issues/330)) ([8695cda](https://github.com/sabadia/novelist/commit/8695cdab51e2844789f8974fce631165f2ffe0625282e00eefb8fb25bdee31c6))
* **workflows:** make the safety classifier optional ([#344](https://github.com/sabadia/novelist/issues/344)) ([1004fb5](https://github.com/sabadia/novelist/commit/1004fb5ec388efcf338f63fbd3f141af1a343fe4a3656b3af5f57d9e45013c06))
* **workflows:** wire the content profile into the pipeline ([#337](https://github.com/sabadia/novelist/issues/337)) ([ea796dc](https://github.com/sabadia/novelist/commit/ea796dc599c1621cb663b9030bb29badb0f676348ac2373d4af23e532332debd))


### Bug Fixes

* **app:** choose the message for a 409 by its code ([#296](https://github.com/sabadia/novelist/issues/296)) ([7628fd9](https://github.com/sabadia/novelist/commit/7628fd9489b45554fc94c8ab02b6aee777b9948fd1f7e8498aefc6da81c8c8db))
* **app:** fit the reader header on a phone ([#316](https://github.com/sabadia/novelist/issues/316)) ([95b3b2b](https://github.com/sabadia/novelist/commit/95b3b2bc8bd0307e61b09ca00e11cec46837b14984ef2585a7464a242ee86807))
* **app:** let release builds use the network and keep the token ([#314](https://github.com/sabadia/novelist/issues/314)) ([1c45657](https://github.com/sabadia/novelist/commit/1c45657c88dd743f16b910671c73023e6fb6bece65403aa800bac2239929c60f))
* **app:** number chapters and scenes as the server does ([#299](https://github.com/sabadia/novelist/issues/299)) ([527e85a](https://github.com/sabadia/novelist/commit/527e85aecc508a15754ef0a537508e6f24b0f114f0654796976ea7609709e813))
* **app:** show viewers the overview without the spending ([#302](https://github.com/sabadia/novelist/issues/302)) ([a17ee46](https://github.com/sabadia/novelist/commit/a17ee4662bb805e4f32a6876e86cffc04c347233da0f2cdfbb7d5a11caf7fc3a))
* **ci:** pull Docker Hub images through a mirror ([#310](https://github.com/sabadia/novelist/issues/310)) ([4d23d6c](https://github.com/sabadia/novelist/commit/4d23d6caad3d0da4bfbba34bcd76faf2e8b728daa87e2d3c748f24dc3cf3be7c))
* **ci:** retry and cache the OpenAPI generator download ([#283](https://github.com/sabadia/novelist/issues/283)) ([e36438e](https://github.com/sabadia/novelist/commit/e36438efcb477ba7fec80b2c6e0a36613c50aee9dd66edbd694ce2cc67435aaf))
* **ci:** retry the NDK download and keep the Gradle cache ([#311](https://github.com/sabadia/novelist/issues/311)) ([c8dea79](https://github.com/sabadia/novelist/commit/c8dea7957f9b5685b81e81831cf4926b7db2fb2eff9aeb336aa17805c45f9b67))
* **workflows:** apply the safety floor to repair proposals ([#336](https://github.com/sabadia/novelist/issues/336)) ([c41ef69](https://github.com/sabadia/novelist/commit/c41ef69492c877edcf01dbe324705d860368f9cb4eeea6b81f20550a62fe1536))


### Documentation

* adult fiction guide, ADR 0012 and threat model ([#340](https://github.com/sabadia/novelist/issues/340)) ([efe50fd](https://github.com/sabadia/novelist/commit/efe50fddb021583c60483d63d79dedfc47cf57df4602e3f49c5abaf52d887a46))

## [1.0.2](https://github.com/sabadia/novelist/compare/v1.0.1...v1.0.2) (2026-12-16)


### Bug Fixes

* **ci:** keep uv.lock in step with the release version ([#213](https://github.com/sabadia/novelist/issues/213)) ([d807de9](https://github.com/sabadia/novelist/commit/d807de98f3c080fa5a6552e5d5f9e39e2d0c5729ed8e9f890eeb4c2b8220e2d8))

## [1.0.1](https://github.com/sabadia/novelist/compare/v1.0.0...v1.0.1) (2026-12-16)


### Bug Fixes

* **ci:** make release-please find v-prefixed tags ([#211](https://github.com/sabadia/novelist/issues/211)) ([1ca8ab3](https://github.com/sabadia/novelist/commit/1ca8ab3f617e819a9887be417c3f07010c0d840dd1186982801dcf2a0c6504e4))
* **ci:** run the wheel and image jobs on a manual release ([#208](https://github.com/sabadia/novelist/issues/208)) ([01c05ab](https://github.com/sabadia/novelist/commit/01c05abd392037c0325bd6a0ae9ef55d55187ed7d05d790e630115bcbf6fab7b))
