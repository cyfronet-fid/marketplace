# Change Log

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/)
and this project adheres to [Semantic Versioning](http://semver.org/).

Please view this file on the master branch, on stable branches it's out of date.

## [5.0.0](https://github.com/cyfronet-fid/marketplace/compare/v4.8.1...v5.0.0) (2026-12-14)


### ⚠ BREAKING CHANGES

* **logging:** an instance that reads the log entries from the output of the container must set RAILS_LOG_TO_STDOUT=true. Without the variable, the entries go to log/production.jsonl.

### Features

* [[#3914](https://github.com/cyfronet-fid/marketplace/issues/3914)] extend the Statistics API with date ranges, a time series and unique views ([#3928](https://github.com/cyfronet-fid/marketplace/issues/3928)) ([3558e65](https://github.com/cyfronet-fid/marketplace/commit/3558e650edc96282f51e4f448bd8948d971c36f0))
* **logging:** [[#3882](https://github.com/cyfronet-fid/marketplace/issues/3882)] select the log destination of each environment with a variable ([#3913](https://github.com/cyfronet-fid/marketplace/issues/3913)) ([3cba80f](https://github.com/cyfronet-fid/marketplace/commit/3cba80fa8f6b8f10128d47997103fc3f053ae2c8))
* **observability:** [[#3882](https://github.com/cyfronet-fid/marketplace/issues/3882)] show query performance in log entries and spans ([#3912](https://github.com/cyfronet-fid/marketplace/issues/3912)) ([efa9863](https://github.com/cyfronet-fid/marketplace/commit/efa98630490fed5f4956aea322256a2ba8ab8398))


### Documentation

* **release:** add the release notes of 5.0.0 for whitelabel nodes ([#3929](https://github.com/cyfronet-fid/marketplace/issues/3929)) ([3267c31](https://github.com/cyfronet-fid/marketplace/commit/3267c318c0f42481ea1a631387281f03b751c9a6))

## [4.8.1](https://github.com/cyfronet-fid/marketplace/compare/v4.8.0...v4.8.1) (2026-12-04)


### Bug Fixes

* **logging:** [[#3882](https://github.com/cyfronet-fid/marketplace/issues/3882)] make each production log line a JSON entry and add trace ids ([#3906](https://github.com/cyfronet-fid/marketplace/issues/3906)) ([2853a8f](https://github.com/cyfronet-fid/marketplace/commit/2853a8f775ffa19bf0d58f34712cc993227606fe))

## [4.8.0](https://github.com/cyfronet-fid/marketplace/compare/v4.7.1...v4.8.0) (2026-11-30)


### Features

* [[#3696](https://github.com/cyfronet-fid/marketplace/issues/3696)] deploy deployable services through ADM instead of IM ([#3834](https://github.com/cyfronet-fid/marketplace/issues/3834)) ([118a266](https://github.com/cyfronet-fid/marketplace/commit/118a2662dfc3221b40026c553421d6b118f0f15d))
* [[#3803](https://github.com/cyfronet-fid/marketplace/issues/3803)] pre-fill deployable service order form with TOSCA defaults ([#3829](https://github.com/cyfronet-fid/marketplace/issues/3829)) ([ab2afd8](https://github.com/cyfronet-fid/marketplace/commit/ab2afd812532c7b6dc12626219958308da5f9751))
* [[#3846](https://github.com/cyfronet-fid/marketplace/issues/3846)] integrate Matomo statistics in place of Google Analytics ([#3855](https://github.com/cyfronet-fid/marketplace/issues/3855)) ([a472c71](https://github.com/cyfronet-fid/marketplace/commit/a472c71d89db89bb7c53dd1aa53dac86ac570df1))
* [[#3847](https://github.com/cyfronet-fid/marketplace/issues/3847)] remove Google Analytics and the old Matomo integration ([#3852](https://github.com/cyfronet-fid/marketplace/issues/3852)) ([6f5a64d](https://github.com/cyfronet-fid/marketplace/commit/6f5a64d125c15e7d7ce49df616782d7f2b73fb0f))
* [[#3853](https://github.com/cyfronet-fid/marketplace/issues/3853)] publish the API as one OpenAPI document ([#3867](https://github.com/cyfronet-fid/marketplace/issues/3867)) ([b82497d](https://github.com/cyfronet-fid/marketplace/commit/b82497d505f0ef44b64f105fc0d0d6f326648f55))
* [[#3872](https://github.com/cyfronet-fid/marketplace/issues/3872)] count Orders as usage_counts_downloads and Opinions from their rows ([#3874](https://github.com/cyfronet-fid/marketplace/issues/3874)) ([00366d8](https://github.com/cyfronet-fid/marketplace/commit/00366d8c04c46234db673a0bcf490cbd11138a3a))
* [[#3881](https://github.com/cyfronet-fid/marketplace/issues/3881)] serve Service statistics to the Resource Catalogue by PID ([#3883](https://github.com/cyfronet-fid/marketplace/issues/3883)) ([16b649a](https://github.com/cyfronet-fid/marketplace/commit/16b649a34c2c02cece0c3bfb7009622d8f62f115))
* add MARKETPLACE_VARIANT support for repo consolidation ([#3760](https://github.com/cyfronet-fid/marketplace/issues/3760)) ([74b36da](https://github.com/cyfronet-fid/marketplace/commit/74b36da40e8240e83b5123676de375c76f86a96c))
* **backoffice:** [[#3832](https://github.com/cyfronet-fid/marketplace/issues/3832)] share the pl code of the eosc.pl differences ([#3856](https://github.com/cyfronet-fid/marketplace/issues/3856)) ([aeb2e99](https://github.com/cyfronet-fid/marketplace/commit/aeb2e9910bfe0b173c63c70b4cfb6883f458999b))
* **deploy:** seed empty databases and add dictionary extraction script ([#3845](https://github.com/cyfronet-fid/marketplace/issues/3845)) ([36362ca](https://github.com/cyfronet-fid/marketplace/commit/36362ca6ba1a277aa0be38085d7dc557ea9c8b03))
* **logging:** [[#3882](https://github.com/cyfronet-fid/marketplace/issues/3882)] write production logs as JSON with OpenTelemetry field names ([#3885](https://github.com/cyfronet-fid/marketplace/issues/3885)) ([1316022](https://github.com/cyfronet-fid/marketplace/commit/1316022f764db2f1c6662b786f467b5545b418ca))
* release monorepo, adm ([6e553f8](https://github.com/cyfronet-fid/marketplace/commit/6e553f864deee531e10546370bc971bcd9c4a32b))
* **sentry:** report all variants and instances to one project ([#3880](https://github.com/cyfronet-fid/marketplace/issues/3880)) ([19251ff](https://github.com/cyfronet-fid/marketplace/commit/19251ff81bd0070ae5eb17fb909950a9001c3fcd))


### Bug Fixes

* [[#3800](https://github.com/cyfronet-fid/marketplace/issues/3800)] align creators box with figma design ([#3844](https://github.com/cyfronet-fid/marketplace/issues/3844)) ([fe7dd51](https://github.com/cyfronet-fid/marketplace/commit/fe7dd512b09d9d617be7e14a521eb1764abe1c9b))
* [[#3807](https://github.com/cyfronet-fid/marketplace/issues/3807)] remove JupyterHub hardcoding from deployments ([#3823](https://github.com/cyfronet-fid/marketplace/issues/3823)) ([57ccb6a](https://github.com/cyfronet-fid/marketplace/commit/57ccb6ab171d6bf97fc43a8df04ad39f6da3ae67))
* [[#3857](https://github.com/cyfronet-fid/marketplace/issues/3857)] send a user who selects an offer to the offer configuration ([#3862](https://github.com/cyfronet-fid/marketplace/issues/3862)) ([6808720](https://github.com/cyfronet-fid/marketplace/commit/6808720acf0ad6bf977e15b0586590f8c0e35d4e))
* **backoffice:** [[#3832](https://github.com/cyfronet-fid/marketplace/issues/3832)] save the copy of an offer as a draft ([#3868](https://github.com/cyfronet-fid/marketplace/issues/3868)) ([f6716a6](https://github.com/cyfronet-fid/marketplace/commit/f6716a66c236f961dbb3ed36872563eeb3a4849c))
* **logging:** [[#3882](https://github.com/cyfronet-fid/marketplace/issues/3882)] write OmniAuth log entries through the application logger ([#3890](https://github.com/cyfronet-fid/marketplace/issues/3890)) ([56ed685](https://github.com/cyfronet-fid/marketplace/commit/56ed685dd16742c3427516fadf431dd58405d6e4))
* repair pl variant spec and Brakeman failures after [#3760](https://github.com/cyfronet-fid/marketplace/issues/3760) ([#3833](https://github.com/cyfronet-fid/marketplace/issues/3833)) ([76a97f1](https://github.com/cyfronet-fid/marketplace/commit/76a97f1c1c85e949a5eb9b6df34caea4a3ede75d))
* resolve duplicate pids in the pid migrations instead of an abort ([#3838](https://github.com/cyfronet-fid/marketplace/issues/3838)) ([971d5b9](https://github.com/cyfronet-fid/marketplace/commit/971d5b98ea0b1ff64991e07da9e7cc30b1ca9407))
* select the events of an OMS by the type of the eventable ([#3863](https://github.com/cyfronet-fid/marketplace/issues/3863)) ([c801a34](https://github.com/cyfronet-fid/marketplace/commit/c801a346869946158fb3f59bad0374df96217b0b))
* show project services without a resource organisation ([#3861](https://github.com/cyfronet-fid/marketplace/issues/3861)) ([65a037d](https://github.com/cyfronet-fid/marketplace/commit/65a037d4b3e1d0d169be1728ba9866730762ff8e))
* skip the reCAPTCHA verification when the widget is off ([#3836](https://github.com/cyfronet-fid/marketplace/issues/3836)) ([b8b0581](https://github.com/cyfronet-fid/marketplace/commit/b8b0581aa2c0f281814b6d8effc076b7a203c1a4))

## [4.7.1](https://github.com/cyfronet-fid/marketplace/compare/v4.7.0...v4.7.1) (2026-10-01)


### Bug Fixes

* [[#3744](https://github.com/cyfronet-fid/marketplace/issues/3744)] rework check-in membership verification ([#3761](https://github.com/cyfronet-fid/marketplace/issues/3761)) ([f77decf](https://github.com/cyfronet-fid/marketplace/commit/f77decff84211be81eeae6a6a897d4eb9695e030))

## [4.7.0](https://github.com/cyfronet-fid/marketplace/compare/v4.6.2...v4.7.0) (2026-09-29)


### Features

* [[#3704](https://github.com/cyfronet-fid/marketplace/issues/3704)] New service layout ([e97b445](https://github.com/cyfronet-fid/marketplace/commit/e97b44515c8995c7d1f492c7a251929a138e123d))

## [4.6.2](https://github.com/cyfronet-fid/marketplace/compare/v4.6.1...v4.6.2) (2026-09-28)


### Bug Fixes

* [[#1991](https://github.com/cyfronet-fid/marketplace/issues/1991)] landing page nodes ([#3793](https://github.com/cyfronet-fid/marketplace/issues/3793)) ([4360d8e](https://github.com/cyfronet-fid/marketplace/commit/4360d8e8227b3531be26071a194f2766aca14e00))

## [4.6.1](https://github.com/cyfronet-fid/marketplace/compare/v4.6.0...v4.6.1) (2026-09-23)


### Bug Fixes

* [[#3765](https://github.com/cyfronet-fid/marketplace/issues/3765)] handle actual AMS/import payload shape for catalogue ([#3778](https://github.com/cyfronet-fid/marketplace/issues/3778)) ([ce9f206](https://github.com/cyfronet-fid/marketplace/commit/ce9f2067ec83245730e8296e472f255b8bc9b52e))
* **importers:** [[#3769](https://github.com/cyfronet-fid/marketplace/issues/3769)] send User-Agent header when fetching logos ([#3784](https://github.com/cyfronet-fid/marketplace/issues/3784)) ([0c85db0](https://github.com/cyfronet-fid/marketplace/commit/0c85db06ff2b995c798c840d9df842662f1fc212))

## [4.6.0](https://github.com/cyfronet-fid/marketplace/compare/v4.5.0...v4.6.0) (2026-09-14)


### Features

* **ams:** add tagged logging to sync pipeline ([#3777](https://github.com/cyfronet-fid/marketplace/issues/3777)) ([945f6e2](https://github.com/cyfronet-fid/marketplace/commit/945f6e2be43356f18ff6e4c36548e473dff9bc45))

## [4.5.0](https://github.com/cyfronet-fid/marketplace/compare/v4.4.7...v4.5.0) (2026-09-07)


### Features

* [[#3633](https://github.com/cyfronet-fid/marketplace/issues/3633)] replace AMS subscriber daemon with job-based sync pipeline ([#3759](https://github.com/cyfronet-fid/marketplace/issues/3759)) ([f195d9a](https://github.com/cyfronet-fid/marketplace/commit/f195d9a7669e4111e573a21a3eafeb6ea989cf28))

## [4.4.7](https://github.com/cyfronet-fid/marketplace/compare/v4.4.6...v4.4.7) (2026-09-03)


### Bug Fixes

* auth mock login redirect and regenerate schema from migrations ([#3742](https://github.com/cyfronet-fid/marketplace/issues/3742)) ([736cc20](https://github.com/cyfronet-fid/marketplace/commit/736cc2048b5d74ba780855fd1688838aab4fe90c))
* build assets once before watching in dev Procfile ([561c797](https://github.com/cyfronet-fid/marketplace/commit/561c7971715f5d55e1baaaa947349caa972dfadd))
* **logos:** [[#3725](https://github.com/cyfronet-fid/marketplace/issues/3725)] rescue invalid urls and corrupt image bytes ([6672332](https://github.com/cyfronet-fid/marketplace/commit/66723329db668ba2629f7274da2b10ce1935e365))
* **logos:** [[#3725](https://github.com/cyfronet-fid/marketplace/issues/3725)] use own default logo for deployable services ([610a5f6](https://github.com/cyfronet-fid/marketplace/commit/610a5f6540bc362b11cb726745c8312b7b9b2398))
* **logos:** [[#3725](https://github.com/cyfronet-fid/marketplace/issues/3725)] verify TLS certificates when fetching logo urls ([adf7818](https://github.com/cyfronet-fid/marketplace/commit/adf7818501fa8edc7125e27937536e4316378e0c))
* repair dev:prime seed task crashing on fresh setup ([#3741](https://github.com/cyfronet-fid/marketplace/issues/3741)) ([056a4c8](https://github.com/cyfronet-fid/marketplace/commit/056a4c828eb04313bfd665afc16ba3eaf56c6adf))

## [4.4.6](https://github.com/cyfronet-fid/marketplace/compare/v4.4.5...v4.4.6) (2026-07-31)


### Bug Fixes

* [] remove html tags from resource description ([6c5f777](https://github.com/cyfronet-fid/marketplace/commit/6c5f777b19f7d4418cf70dabc57122d0055a65f0))

## [4.4.5](https://github.com/cyfronet-fid/marketplace/compare/v4.4.4...v4.4.5) (2026-07-30)


### Bug Fixes

* [[#3723](https://github.com/cyfronet-fid/marketplace/issues/3723)] change service url for services ([965a7f8](https://github.com/cyfronet-fid/marketplace/commit/965a7f8c90e7c60d572d3e87f76fbe4604266c20))
* add info about missing tosca template ([d4b8c0b](https://github.com/cyfronet-fid/marketplace/commit/d4b8c0bb33e0b6423d9fe92f18576089780d64ad))

## [4.4.4](https://github.com/cyfronet-fid/marketplace/compare/v4.4.3...v4.4.4) (2026-07-15)


### Bug Fixes

* [[#3675](https://github.com/cyfronet-fid/marketplace/issues/3675)] add dynamic default offer creation for da ([e1d1227](https://github.com/cyfronet-fid/marketplace/commit/e1d1227b0f103d91bf6cbe1319af3cbaa76462fe))

## [4.4.3](https://github.com/cyfronet-fid/marketplace/compare/v4.4.2...v4.4.3) (2026-07-14)


### Bug Fixes

* [[#3726](https://github.com/cyfronet-fid/marketplace/issues/3726)] fix vo auth on preproduction ([b186bec](https://github.com/cyfronet-fid/marketplace/commit/b186becfab1cb040f3bae43a4ee0271db75f6de5))

## [4.4.2](https://github.com/cyfronet-fid/marketplace/compare/v4.4.1...v4.4.2) (2026-06-29)


### Bug Fixes

* [[#3711](https://github.com/cyfronet-fid/marketplace/issues/3711)] default datasource order type ([2f40a0e](https://github.com/cyfronet-fid/marketplace/commit/2f40a0e2e2e6704380324b950097137f4f0fb2ec))
* federated search api changes ([#3716](https://github.com/cyfronet-fid/marketplace/issues/3716)) ([fe0b946](https://github.com/cyfronet-fid/marketplace/commit/fe0b9460906ce081362ce1d2955320150a7e0b84))
* links in project view da ([#3715](https://github.com/cyfronet-fid/marketplace/issues/3715)) ([eea24e6](https://github.com/cyfronet-fid/marketplace/commit/eea24e6bb72755e6680bb22905732e50df347ebe))

## [4.4.1](https://github.com/cyfronet-fid/marketplace/compare/v4.4.0...v4.4.1) (2026-06-24)


### Bug Fixes

* [] change sidekiq version ([3f45da6](https://github.com/cyfronet-fid/marketplace/commit/3f45da6273411964304a5b4c99f1f0e326f25749))

## [4.4.0](https://github.com/cyfronet-fid/marketplace/compare/v4.3.1...v4.4.0) (2026-06-23)


### Features

* [[#3590](https://github.com/cyfronet-fid/marketplace/issues/3590)] run the service - require vo membership ([4180275](https://github.com/cyfronet-fid/marketplace/commit/418027559a110315570d3263adc5ec8fc4d0b6f9))
* [[#3631](https://github.com/cyfronet-fid/marketplace/issues/3631)] rename deployable services to applications ([820cbdf](https://github.com/cyfronet-fid/marketplace/commit/820cbdf95836918bdb7a2ac6599c278f2c375cbb))
* [[#3632](https://github.com/cyfronet-fid/marketplace/issues/3632)] Rename provider to organisation ([#3639](https://github.com/cyfronet-fid/marketplace/issues/3639)) ([fc4909f](https://github.com/cyfronet-fid/marketplace/commit/fc4909f19167116edf89b04af59fc5112e42b51e))
* [[#3658](https://github.com/cyfronet-fid/marketplace/issues/3658)] V6 profile migration ([207737c](https://github.com/cyfronet-fid/marketplace/commit/207737c0e8ae1c8e366ed1275030e0742aab6666))


### Bug Fixes

* [[#3438](https://github.com/cyfronet-fid/marketplace/issues/3438)] change meta descriptions ([a57a7fb](https://github.com/cyfronet-fid/marketplace/commit/a57a7fb8979bbb430127ddaf23568a3c6c04c231))
* [[#3637](https://github.com/cyfronet-fid/marketplace/issues/3637)] federated search api switch ([ceeb825](https://github.com/cyfronet-fid/marketplace/commit/ceeb825256d9cc1dc88d046db025da70ab4cb1a2))
* [[#3647](https://github.com/cyfronet-fid/marketplace/issues/3647)] fix providers redirection ([b8b1f82](https://github.com/cyfronet-fid/marketplace/commit/b8b1f821a317dbdf1d072f82c3a1fdb0a05f77f6))
* [[#3656](https://github.com/cyfronet-fid/marketplace/issues/3656)] fix broken catalogue logo ([a1b658e](https://github.com/cyfronet-fid/marketplace/commit/a1b658ee7625dfd9e03aec4524c46b5da170cc41))
* [[#3683](https://github.com/cyfronet-fid/marketplace/issues/3683)] address V6 PC import regressions ([#3694](https://github.com/cyfronet-fid/marketplace/issues/3694)) ([56f8d73](https://github.com/cyfronet-fid/marketplace/commit/56f8d73460da7b1998b752744733f40a0a85a6fe))
* [[#3684](https://github.com/cyfronet-fid/marketplace/issues/3684)] fix projects recommendations ([0ec51e6](https://github.com/cyfronet-fid/marketplace/commit/0ec51e6a2272e3b5596a64484a3ea8fff55041d6))
* [[#3684](https://github.com/cyfronet-fid/marketplace/issues/3684)] import parent scientific domain from V6 payload ([bfb79aa](https://github.com/cyfronet-fid/marketplace/commit/bfb79aa3b40c9320d885428eefb2a59e41d0be3a))
* [[#3695](https://github.com/cyfronet-fid/marketplace/issues/3695)] broken deployable application logo ([bde26c3](https://github.com/cyfronet-fid/marketplace/commit/bde26c3afaefa26397dcd9ef64469c2a1a44965a))
* [[#3702](https://github.com/cyfronet-fid/marketplace/issues/3702)] allow PC services without scientific domains ([fa469ec](https://github.com/cyfronet-fid/marketplace/commit/fa469ec44afd4e610e7798f61ec4df40501d6583))
* [] Services import endpoint ([d3a0b23](https://github.com/cyfronet-fid/marketplace/commit/d3a0b23100b2020cf89ff00b35fcf85194d9b1f0))
* [] Services import endpoint ([b685ec1](https://github.com/cyfronet-fid/marketplace/commit/b685ec17b7c809f0fe1cf6998085c10f0ef75dba))
* [AdHoc] DS 'Go to service' button ([#3627](https://github.com/cyfronet-fid/marketplace/issues/3627)) ([02aa994](https://github.com/cyfronet-fid/marketplace/commit/02aa9941e56adba7892115b17f523d5c332d0734))
* address Brakeman warnings ([#3706](https://github.com/cyfronet-fid/marketplace/issues/3706)) ([5bfb02e](https://github.com/cyfronet-fid/marketplace/commit/5bfb02e4db322cabfc7f0461dd49f30c3956172e))
* change federated search base api url ([00a8146](https://github.com/cyfronet-fid/marketplace/commit/00a81460fd5da714c929adf45ad0ab19a42c910d))

## [4.3.1](https://github.com/cyfronet-fid/marketplace/compare/v4.3.0...v4.3.1) (2026-02-18)


### Bug Fixes

* [] Datasources import ([b3f1fec](https://github.com/cyfronet-fid/marketplace/commit/b3f1fec21e06b7701b177cdc4c79c3396c202ad1))

## [4.3.0](https://github.com/cyfronet-fid/marketplace/compare/v4.2.0...v4.3.0) (2026-02-16)


### Features

* [[#3444](https://github.com/cyfronet-fid/marketplace/issues/3444)] implement AMS queue ([12edc57](https://github.com/cyfronet-fid/marketplace/commit/12edc57257fdede6ebddb790bd1c58ec0b52a529))
* [[#3444](https://github.com/cyfronet-fid/marketplace/issues/3444)] implement AMS queue ([78d1ed1](https://github.com/cyfronet-fid/marketplace/commit/78d1ed196916c784bd4520df5669c575ecb8f9e8))
* [[#3595](https://github.com/cyfronet-fid/marketplace/issues/3595)] Fix DS plain text pass ([38b9a5b](https://github.com/cyfronet-fid/marketplace/commit/38b9a5bdebc596096f43e802939ce29bc90dc683))


### Bug Fixes

* [[#3599](https://github.com/cyfronet-fid/marketplace/issues/3599)] Fix projects view when DS is involved ([#3611](https://github.com/cyfronet-fid/marketplace/issues/3611)) ([71a2feb](https://github.com/cyfronet-fid/marketplace/commit/71a2feb4fa364e82f891b874fd907133aa7da860))
* [#HOTFIX] Safe Node name ([0a7aea9](https://github.com/cyfronet-fid/marketplace/commit/0a7aea9122f3d6cd80742a7564ec8369fa2f4b31))
* [#HOTFIX] Safe Node name ([cb294c4](https://github.com/cyfronet-fid/marketplace/commit/cb294c4caf3d23043430441a5d48a8528573f282))

## [4.2.0](https://github.com/cyfronet-fid/marketplace/compare/v4.1.4...v4.2.0) (2026-01-21)


### Features

* Add polymorphic orderable and infra tracking ([#3584](https://github.com/cyfronet-fid/marketplace/issues/3584)) ([62a947f](https://github.com/cyfronet-fid/marketplace/commit/62a947fbcbb1ee466a052007e4712ff9a8500863))


### Bug Fixes

* [[#3531](https://github.com/cyfronet-fid/marketplace/issues/3531)] Fix deployable services synchronization ([#3588](https://github.com/cyfronet-fid/marketplace/issues/3588)) ([64e196f](https://github.com/cyfronet-fid/marketplace/commit/64e196f3f30ede42fc1431694c297d5e038571b4))
* [[#3581](https://github.com/cyfronet-fid/marketplace/issues/3581)] Fix the "node" in DS Serializer ([f818830](https://github.com/cyfronet-fid/marketplace/commit/f8188303d2e5a9435403e47d2e0a03dcf718aa60))

## [4.1.4](https://github.com/cyfronet-fid/marketplace/compare/v4.1.3...v4.1.4) (2025-12-05)


### Bug Fixes

* [[#3569](https://github.com/cyfronet-fid/marketplace/issues/3569)] Fix projects ([3f2b66f](https://github.com/cyfronet-fid/marketplace/commit/3f2b66f1b77923b8b4ed2dc7ed99c8d15cf4cf9e))

## [4.1.3](https://github.com/cyfronet-fid/marketplace/compare/v4.1.2...v4.1.3) (2025-10-24)


### Bug Fixes

* Return proper deployment DNS for Deployable Service ([73f94d8](https://github.com/cyfronet-fid/marketplace/commit/73f94d873ea98b79bdbc05deb51aa4a50e171c86))

## [4.1.2](https://github.com/cyfronet-fid/marketplace/compare/v4.1.1...v4.1.2) (2025-10-09)


### Bug Fixes

* Creating pidfile ([2bfbcc4](https://github.com/cyfronet-fid/marketplace/commit/2bfbcc4859ba8bb8304b02a7abc2ff26b8a278fd))

## [4.1.1](https://github.com/cyfronet-fid/marketplace/compare/4.1.0...4.1.1) (2025-10-09)

### Bug Fixes

* [HOTFIX] Federated Search API Request in Beyond Scope (92f02c60)

## [4.1.0](https://github.com/cyfronet-fid/marketplace/compare/3.61.0...4.1.0) (2025-10-09)

### Features

* [[#221](https://github.com/cyfronet-fid/marketplace/issues/221)] Expose search API ([f2f9491](https://github.com/cyfronet-fid/marketplace/commit/f2f9491a06763c42794a9de593c701f819f950ff))


### Bug Fixes

* add auto_strip to email field ([9120ccb](https://github.com/cyfronet-fid/marketplace/commit/9120ccbce0b143413262d45a7aee3b02747845f9))
* Call Infrastructure Manager with proper credentials ([3687fb3](https://github.com/cyfronet-fid/marketplace/commit/3687fb3c889ea1da297aae0a090318ab4cab7407))

## [3.61.0](https://github.com/cyfronet-fid/marketplace/compare/3.60.0...v3.61.0) (2025-09-17)


### Features

* [#[#1556](https://github.com/cyfronet-fid/marketplace/issues/1556)] Add offer support to Deployable Services ([a748edf](https://github.com/cyfronet-fid/marketplace/commit/a748edfcd9e281579e926d1e525f3d6c10319a50))

## [3.60.0](https://github.com/cyfronet-fid/marketplace/compare/3.59.0...3.60.0) (2025-09-05)

### Features

* [[#101](https://github.com/cyfronet-fid/marketplace/issues/101)] Add unit to the constant parameter ([d282d28](https://github.com/cyfronet-fid/marketplace/commit/d282d28c8cc21d208d2aa79fdc8fc5d138a16792))
* [[#129](https://github.com/cyfronet-fid/marketplace/issues/129)] Provider creation wizard form ([968d6c0](https://github.com/cyfronet-fid/marketplace/commit/968d6c077883f708f077f107ed1170425f676a5f))
* [[#132](https://github.com/cyfronet-fid/marketplace/issues/132)] Add panel for accept providers ([38f8467](https://github.com/cyfronet-fid/marketplace/commit/38f84679e760e4f1b6d179c3ac275ed077c75c95))
* [[#157](https://github.com/cyfronet-fid/marketplace/issues/157)] Availability counters in Offers ([348b1c7](https://github.com/cyfronet-fid/marketplace/commit/348b1c71db2b717b592d3acd26b39878aef29ef9))
* [[#215](https://github.com/cyfronet-fid/marketplace/issues/215)] Subscription on multiple Catalogues ([4d5b00e](https://github.com/cyfronet-fid/marketplace/commit/4d5b00e9631ae0024b57a0f7a11c3968c7a2cd82))
* [[#3214](https://github.com/cyfronet-fid/marketplace/issues/3214)] Add new offer design ([7c4d003](https://github.com/cyfronet-fid/marketplace/commit/7c4d0038fd06389e90a55efc0b55c25e271b46d2))
* [[#3228](https://github.com/cyfronet-fid/marketplace/issues/3228)] Add meta tags to the application's header ([51c2d22](https://github.com/cyfronet-fid/marketplace/commit/51c2d22177c359c8624c4caef0da0898ce132de1))
* [[#3230](https://github.com/cyfronet-fid/marketplace/issues/3230)] Help section syles ([0e0a957](https://github.com/cyfronet-fid/marketplace/commit/0e0a9574bac8e9dde7e26de323efb81c0ba6a6e6))
* [[#3414](https://github.com/cyfronet-fid/marketplace/issues/3414)] Add node field and fix integration ([43ec869](https://github.com/cyfronet-fid/marketplace/commit/43ec869214bac22044e122412c1c7aa46ba5bafa))
* [[#3418](https://github.com/cyfronet-fid/marketplace/issues/3418)] Hide additional fields in the project creation form ([258d051](https://github.com/cyfronet-fid/marketplace/commit/258d051a5c79948c7868f81f822364c0b33f0613))
* [[#3423](https://github.com/cyfronet-fid/marketplace/issues/3423)] Add recommended offers to the project view ([734380b](https://github.com/cyfronet-fid/marketplace/commit/734380b8deb4dc8402d6f79884a985bb0e480a5d))
* [[#3441](https://github.com/cyfronet-fid/marketplace/issues/3441)] Add node information to the frontend ([6ed2d18](https://github.com/cyfronet-fid/marketplace/commit/6ed2d18decd62edf6eca81d9f6e8556510dec296))
* [[#3484](https://github.com/cyfronet-fid/marketplace/issues/3484)] Add deployable services ([#3495](https://github.com/cyfronet-fid/marketplace/issues/3495)) ([b1a4cea](https://github.com/cyfronet-fid/marketplace/commit/b1a4ceaf3c228484cf3c5618e138a764ac6e2a9a))
* [[#3493](https://github.com/cyfronet-fid/marketplace/issues/3493)] Add user roles API endpoint ([113d7a6](https://github.com/cyfronet-fid/marketplace/commit/113d7a6c05cde3421a879b9e6ee3b62ca380d0ee))
* [[#37](https://github.com/cyfronet-fid/marketplace/issues/37)] New backoffice's design ([9a54aac](https://github.com/cyfronet-fid/marketplace/commit/9a54aaca419033ebaae3be6ee205bf126816b0e4))
* [[#4](https://github.com/cyfronet-fid/marketplace/issues/4)] Add statuses changes to providers and catalogues ([78ceb9a](https://github.com/cyfronet-fid/marketplace/commit/78ceb9a0af8cbf02e5f9c485601c266403d0b43f))
* [[#5](https://github.com/cyfronet-fid/marketplace/issues/5)] Add delete action for services ([7ec2302](https://github.com/cyfronet-fid/marketplace/commit/7ec2302da061b95e91af8c35ad213ddaf0bc05c6))
* [[#65](https://github.com/cyfronet-fid/marketplace/issues/65)] Add multiple status changes to objects ([e3c8d84](https://github.com/cyfronet-fid/marketplace/commit/e3c8d841730298192e735719485f474ad159e98e))
* [[#83](https://github.com/cyfronet-fid/marketplace/issues/83)] Remove default offer ([feb4443](https://github.com/cyfronet-fid/marketplace/commit/feb4443b247a5a7c4d5cedf7a53ff08577ab138f))
* []Add logos endpoint for catalogues ([362d3b8](https://github.com/cyfronet-fid/marketplace/commit/362d3b8f35b7bb2ac5e315db66feb82c224b2447))
* [3480] Apply new tab feature to header ([7fb7b1c](https://github.com/cyfronet-fid/marketplace/commit/7fb7b1ce9facc5909ae7b7319a816f6665f1b7b7))


### Bug Fixes

* [[#3187](https://github.com/cyfronet-fid/marketplace/issues/3187), [#3188](https://github.com/cyfronet-fid/marketplace/issues/3188), [#3189](https://github.com/cyfronet-fid/marketplace/issues/3189), [#3191](https://github.com/cyfronet-fid/marketplace/issues/3191)] New design fixes ([da85e12](https://github.com/cyfronet-fid/marketplace/commit/da85e12cf0ac4cb3c3b4a95e893f30fac989ee48))
* [[#3193](https://github.com/cyfronet-fid/marketplace/issues/3193)-3195] Fix the ordering configuration panel ([c8650f8](https://github.com/cyfronet-fid/marketplace/commit/c8650f8d3e2b5e84c1b1a1111ce415d765eff70c))
* [[#3247](https://github.com/cyfronet-fid/marketplace/issues/3247)] CUD catalogues actions for ESS transformer ([4749ff6](https://github.com/cyfronet-fid/marketplace/commit/4749ff615741f8ab14a3c1c7d6b7c9af8d9a42c4))
* [[#3254](https://github.com/cyfronet-fid/marketplace/issues/3254)] Fixes for offers feature ([ebd29f8](https://github.com/cyfronet-fid/marketplace/commit/ebd29f85ee8ba15dd6dc0d86fdda748baa8e3a25))
* [[#3292](https://github.com/cyfronet-fid/marketplace/issues/3292)] Fix ruby upgrade ([0a881d9](https://github.com/cyfronet-fid/marketplace/commit/0a881d924ec67891735e61885fef1dbea1524470))
* [[#3299](https://github.com/cyfronet-fid/marketplace/issues/3299)] overflow accordion fix ([236dcb3](https://github.com/cyfronet-fid/marketplace/commit/236dcb3725aa8590f77edf70b6c8c58b0a91838c))
* [[#3300](https://github.com/cyfronet-fid/marketplace/issues/3300)] Fix service opinion form ([b8ad897](https://github.com/cyfronet-fid/marketplace/commit/b8ad897ebe1bb7729538d128aa53bdebc3cdd817))
* [[#3337](https://github.com/cyfronet-fid/marketplace/issues/3337)] Fix login in ordering ([409d4c2](https://github.com/cyfronet-fid/marketplace/commit/409d4c29ac3ddeb6bc27f7b8e57b1f88b8af7b45))
* [[#3404](https://github.com/cyfronet-fid/marketplace/issues/3404)] Update eosc beyond logo ([135c5d8](https://github.com/cyfronet-fid/marketplace/commit/135c5d869ca4dbd5a03e189a2c1a171f37024bf7))
* [[#3415](https://github.com/cyfronet-fid/marketplace/issues/3415)] removal of FAQ link on LP ([52f363e](https://github.com/cyfronet-fid/marketplace/commit/52f363e76086e6b0dfdb4203b75b5389a5b47ee7))
* [[#47](https://github.com/cyfronet-fid/marketplace/issues/47)] Remove `no_offers` message form delete services ([f0c5c58](https://github.com/cyfronet-fid/marketplace/commit/f0c5c58e02bfc237d88574f8126984ed8dd26729))
* [[#73](https://github.com/cyfronet-fid/marketplace/issues/73)] add to favourites title fix ([e2a42e1](https://github.com/cyfronet-fid/marketplace/commit/e2a42e1b41c0995b80080e19d243dceaa5f20b4d))
* [[#95](https://github.com/cyfronet-fid/marketplace/issues/95)] Fix adding a new offer ([ec9e1db](https://github.com/cyfronet-fid/marketplace/commit/ec9e1dbaf9fdea53e44a4623be65a0db8ecc1a82))
* [] Add meta tags to the main page ([f0eddf6](https://github.com/cyfronet-fid/marketplace/commit/f0eddf62f4f38448495d34d1b16b104bda264e46))
* [] Customizable link for the main page helpdesk form ([ba9340c](https://github.com/cyfronet-fid/marketplace/commit/ba9340c67bb13e603a1a0f667e04ed30fa7b3bc2))
* [#HOTFIX] Collapse all filters by default ([b9f2b41](https://github.com/cyfronet-fid/marketplace/commit/b9f2b419251865bf60efa6c83acad5e94bae3f58))
* [#HOTFIX] Fix executive internal server error ([50327ef](https://github.com/cyfronet-fid/marketplace/commit/50327efaa4a348b0ff8efe27da4e398615bb3bf3))
* [#HOTFIX] Propagation of service relationships ([731fd19](https://github.com/cyfronet-fid/marketplace/commit/731fd198d285275247e47089f0b06ba6c0c14726))
* [#HOTFIX] Propagation of service relationships ([c12509f](https://github.com/cyfronet-fid/marketplace/commit/c12509f4c2aff6b7ad792090f43e11e7ac6656d8))
* [#HOTFIX] Propagation of service relationships ([2867b69](https://github.com/cyfronet-fid/marketplace/commit/2867b6922adac00c667638c847e1ead1b1475db3))
* [HOTFIX] Bundle view ([70aabd2](https://github.com/cyfronet-fid/marketplace/commit/70aabd24d4af8c65fa0239c2788f2ec8eecb75b9))


## [3.59.1] 2025-07-24

### Added

- Possibility to run concurrent tests (@goreck888)

### Fixed

- Styles in backoffice and landing page (@jarekzet)
- Login prompt in ordering scope (@goreck888)
- Category selection in the backoffice search (@goreck888)
- Github actions on workflow dispatch (@goreck888)
- Optimization of categories query (@goreck888)

### Deprecated

- environment variable `HOME_PAGE_EXTERNAL_LINKS_ENABLED` (@goreck888)

## [3.59.0] 2025-06-18

### Added

- Simplify project creation form (@wujuu)
- Offer recommendations in project view (@wujuu)
- Node information (@goreck888)
- Unit to the constant offer parameter (@goreck888)
- `Save as draft` and `Duplicate` features for offer form (@maria-j-k) 
- Publish/Suspend/Unpublish actions for multiple Providers and Catalogues (@goreck888, @jarekzet)
- Approval panel for new providers (@goreck888)

### Changed
 
- Unlock unpublish/suspend and delete actions for active providers and catalogues (@goreck888)
- New backoffice view (@jarekzet, goreck888)
- Other settings tab visible only for users with service portfolio manager role (@maria-j-k)
- Logo in catalogues, services, providers is not required. Set default logo for each (@maria-j-k)
- Status bar with actions buttons in detail and edit views for services, catalogues and providers (@maria-j-k)
- role name `service_portfolio_manager` to `coordinator` (@goreck888)

### Fixed

- Number of requests handling data_administrators scope (@goreck888)
- Show pop-up on add to favourites (@maria-j-k)
- Pre-fill administrator data in catalogues creation form (@maria-j-k)
- Bundle status changes to draft if any of its offers changes the status from public to other (@maria-j-k)
- Fix access_type validator in offer (@maria-j-k)
- Compare/Favourite icons on the service page (@jarekzet)
- Back to previous button fixed (@maria-j-k)
- Removed `no_offers` message in deleted services (@goreck888)
- Redirect to login when unlogged user is ordering a service(@goreck888)
- Propagation of service relationships (@goreck888)

### Security

- Update dependencies (@goreck888)
- Postgres update from 14.1 to 16.4 (@goreck888)
- Remove most of services from database (@maria-j-k)

### Changed

- Unlock unpublish/suspend and delete actions for active providers and catalogues (@goreck888)
- New backoffice view (@jarekzet, goreck888)
- Other settings tab visible only for users with service portfolio manager role (@maria-j-k)
- Logo in catalogues, services, providers is not required. Set default logo for each (@maria-j-k)
- Status bar with actions buttons in detail and edit views for services, catalogues and providers (@maria-j-k)
- Postgres update from 14.1 to 16.4 (@goreck888)

### Fixed

- Number of requests handling data_administrators scope (@goreck888)
- Show pop-up on add to favourites (@maria-j-k)
- Pre-fill administrator data in catalogues creation form (@maria-j-k)
- Bundle status changes to draft if any of its offers changes the status from public to other (@maria-j-k)
- Fix access_type validator in offer (@maria-j-k)
- Compare/Favourite icons on the service page (@jarekzet)
- Back to previous button fixed (@maria-j-k)
- Removed `no_offers` message in deleted services (@goreck888)
- Propagation of service relationships (@goreck888)

### Security

- Update dependencies (@goreck888)

## [3.58.1]

### Changed

- Customizable eosc helpdesk link (@goreck888)

## [3.58.0] 2025-04-01

### Added

- Add save as draft feature to offers form (@maria-j-k, @jarekzet)
- Add duplicate offer feature to offers form (@maria-j-k)
- Readme section about manual dev setup (@Michal-Kolomanski)

### Added
- Handling data administrator scope in the backoffice (@goreck888)
- Statuses changes for providers and catalogues (@goreck888)
- Delete button for services (@goreck888)

### Fixed

- Fitting to EOSC SQA requirements (@goreck888)
- Log in in the ordering scope (@goreck888)
- Update EOSC Beyond logo and style improvements (@goreck888, @jarekzet)

### Security

- Update dependencies (@goreck888)

## [3.57.0]

### Changed

- New design for bundles (@jarekzet, @goreck888)
- Add Exit button to offers form (@maria-j-k)

### Fixed

- Overflow of select list in forms (@jarekzet)
- Fix access_type validator in offer (@maria-j-k)

### Security

- Update ruby to 3.3.0 and rails to 7.3.1.4 (@goreck888)
- Update ruby gems (@goreck888)

## [3.56.2]

### Fixed

- Offer's form content and actions (@goreck888)

## [3.56.1] 2024-04-17

### Changed

- Information text in the front page (@jarekzet)

## [3.56.0] 2024-04-09

### Added

- New design for the offer's form (@wujuu, @jarekzet, @goreck888)

### Fixed

- CUD catalogue actions for ESS transformer (@goreck888)

## [3.55.4] 2024-03-15

### Changed

- New project form fields validations (@maria-j-k)

## [3.55.3] 2024-02-21

### Added

- Logos endpoint for catalogues (@goreck888)
- Share metatags in the application header (@goreck888)
- New design in the Help Section (@jarekzet)

### Changed

- Help section available under `/user_documentation` instead of `/help` (@wujuu)

### Fixed

- Bundle view (@goreck888)

## [3.55.2] 2024-02-19

### Added

- Catalogues to the Backoffice (@wujuu)

## [3.55.2] 2024-02-19

### Added

- Suspended view for providers and catalogues (@goreck888)

### Fixed

- Minor style and design fixes (@jarekzet, @goreck888)
- Catalogue serializer (@wujuu)
- Catalogue importer (@wujuu)

## [3.55.1] 2024-02-08

### Added

- Link to research products related to the datasource (@goreck888)

## [3.55.0] 2024-02-06

### Added

- View of the suspended services and datasources (@goreck888)

### Changed

- Service page design (@jarekzet, @goreck888)
- Requesting similar services recommendations through RS Facade (@goreck888)
- Catalogue page and importers (@wujuu)

### Fixed

- Typo in the landing page (@goreck888)

### Security

- Update ruby to 3.3.0 (@goreck888)
- Update rails to 6.1.7.6 (@goreck888)

## [3.54.2] 2023-12-27

### Changed

- Interoperability patterns serialized as a separated field (@goreck888)
- Renamed `all catalogs` to `all resources` (@goreck888)

### Fixed

- JMS import status flow (@goreck888)

## [3.54.1] 2023-12-07

### Added

- Displaying default logo for services without imported logo (@goreck888)

## [3.54.0] 2023-12-07

### Added

- Task for healing case of tags (@goreck888)

### Fixed

- Serialize guidelines as their names instead of pids (@goreck888)
- Serialize Interoperability patterns without `EOSC::` prefix (@goreck888)

## [3.53.2] 2023-12-06

### Removed

- Interoperability patterns from the tag list (@goreck888)

## [3.53.1] 2023-11-30

### Fixed

- Datasource serializer's safe attributes navigation (@goreck888)

## [3.53.0] 2023-11-30

### Added

- Access type to the research products (@goreck888)

### Fixed

- User action connected to "Back to search" button (@wujuu)
- Displaying monitoring data in the datasources view (@goreck888)

## [3.52.0] 2023-11-08

### Added

- Datasources as services subprofiles (@goreck888)
- Receiving EOSC PIDs (@goreck888)

## [3.51.1] 2023-10-31

### Fixed

- Views and usage statistics cache for Providers, Services and Datasources (@goreck888)

## [3.51.0] 2023-10-31

### Added

- Optional hiding offers dedicated for bundle (@goreck888)
- Possibility to tag offers and bundles (@goreck888)
- User suggestion input for bundle capabilities of goals values (@goreck888)
- Bundle details view (@jarekzet, @goreck888)
- Pin Research Products to the Projects (@goreck888, @jarekzet)

### Changed

- Bundle linking available for all types of offers (@goreck888)
- Improvements for the UI in the Marketplace's projects (@jarekzet, @goreck888)

### Fixed

- Blocked connecting drafted offers to the bundle (@goreck888)
- Adding parameters to the bundled offer (@goreck888)
- Handling errors on the offer's destroy (@goreck888)
- Ordering another bundle in the same service (@goreck888)
- Linking one main offer with multiple bundles (@goreck888)
- Random failing tests (@goreck888)
- Offer status validation when bundle is published (@goreck888)
- Question link in the datasource page (@goreck888)

## [3.50.0] 2023-08-30

### Added

- Receiving `suspended` resources status from the Provider's Component (@goreck888)

### Fixed

- Showing a similar services recommendation panel (@goreck888)

## [3.49.2] 2023-07-31

## [3.49.0] 2023-06-27

### Fixed

- Feedback form (@michal-szostak)

## [3.48.3] 2023-06-16

### Added

- API endpoints for search service data(@goreck888)

## [3.48.2] 2023-06-13

### Fixed

- Minor view bugs and typos (@jarekzet, @goreck888)

## [3.48.1] 2023-05-24

### Fixed

- Resource organisation instead of service name in "Provided by" fields (@goreck888)

## [3.48.0] 2023-05-23

### Added

- Bundles functionality (@goreck888)
- Improvements for the UI of bundles (@jarekzet)
- Interoperability guidelines import (@michal-szostak)
- New task to create data dumps for SOLR (@goreck888)
- Live update for SOLR collections (@goreck888)

### Changed

- Datasources as services (@goreck888)
- Design of Bundle configuration's step (@jarekzet, @goreck888)

### Fixed

- REST data import token exchange (@goreck888)

## [3.47.3] 2023-04-03

### Fixed

- Path flow between the marketplace and the user dashboard (@goreck888)

## [3.47.2] 2023-03-31

### Changed

- Adjustment buttons color to the new landing page (@goreck888)

## [3.47.1] 2023-03-16

### Changed

- Primary styles colors (@goreck888)

## [3.47.0] 2023-03-14

### Changed

- New landing page (@jarekzet, @goreck888)

## [3.46.0] 2023-02-28

## [3.45.2] 2023-01-27

## [3.45.1] 2023-01-20

### Added

- Service statistics available for all users (@goreck888)

## [3.45.0] 2023-01-10

### Added

- EOSC Portal monitoring data to the service details view (@goreck888)

### Changed

- AAI authorization endpoints (@goreck888)

### Fixed

- Styles in the datasources views (@jarekzet)
- Displaying search bar in the backoffice (@jarekzet)

## [3.44.6] 2022-12-08

### Fixed

- Services import endpoint (@goreck888)

## [3.44.5] 2022-12-06

## [3.44.4] 2022-11-29

### Changed

- The new design of the Marketplace (@jarekzet, @goreck888)

## [3.44.3] 2022-11-28

## [3.44.2] 2022-11-22

### Fixed

- EOSC Explore banner link (@goreck888)

## [3.44.1] 2022-11-11

## [3.44.0] 2022-11-11

## [3.43.5] 2022-11-10

## [3.43.4] 2022-11-07

### Added

- Research categories filter (@goreck888)

## [3.43.3] 2022-11-04

### Changed

- Links in the homepage redirect to the EOSC Search Service (@goreck888)

## [3.43.1] 2022-11-03

## [3.43.1] 2022-11-03

## [3.43.0] 2022-10-25

### Added

- Horizontal services (@goreck888)
- Research categories for services (@goreck888)
- Datasources (@goreck888)

### Deprecated

- Importing Providers and Services with ids in
  an old format (without catalogue prefix) (@goreck888)

## [3.42.1] 2022-10-21

### Fixed

- import `catalogue_id` for a service (@goreck888)

## [3.42.0] 2022-10-04

### Added

- Similar services recommendations in the service details page (@goreck888)

## [3.41.0] 2022-08-29

### Fixed

- Styles in menus and forms (@jarekzet)
- Link to the provider/resource dashboard depending on catalogue id (@goreck888)

## [3.40.0] 2022-07-15

### Added

- Marketplace API link under the "My EOSC Marketplace" menu (@goreck888)

## [3.39.0] 2022-07-12

### Changed

- Date format in parameters from `mm-d-yyyy` to `d-mm-yyyy` (@goreck888)

### Fixed

- Communities and infrastructure section on the home page (@kmarszalek)
- Alphabetical sorting of providers in the backoffice resource form (@goreck888)

## [3.38.0] 2022-06-20

### Added

- Dependencies for Provider Profile v4.0 (@kmarszalek)
- Catalogue for Resource Profile 4.0 (@goreck888)
- Abbreviation for the Resource Profile 4.0 (@goreck888)
- Hosting Legal Entity for the Provider Profile 4.0 with backward compatibility (@goreck888)
- Related Platforms for the Resource Profile 4.0 with backward compatibility (@goreck888)

### Changed

- Move Structure Types from `Other` to `Classification`
  section in the Resource Profile 4.0 (@goreck888)
- `Multimedia` and `UseCases` urls specified
  in the Resource Profile 4.0 with backward compatibility (@goreck888)
- Replace `OpenAIRE Explore` banner with the
  `EOSC Explore` one for `EOSC` tagged resources (@goreck888)
- Limit `pc_subscriber` queue to only one thread (@goreck888)

### Deprecated

- `OPENAIRE_NOTEBOOKS__HARDCODED_LINK` environmental variable (@goreck888)

### Fixed

- JMS Resource update on missing providers (@goreck888)

## [3.37.0] 2022-05-17

### Added

- CSS mods for better visibility of vocabularies
  hierarchy in the backoffice (@jarekzet, @goreck888)

### Changed

- Improve multi checkbox filters with `indeterminate` parent state (@goreck888)

### Removed

- Tours designed for old features in the profile and resource view (@goreck888)

## [3.36.1] 2022-05-05

### Fixed

- Providers import (@kmarszalek)

### Removed

- Unique constraints from name and abbreviation for Provider (@kmarszalek)

## [3.36.0] 2022-04-19

### Changed

- The request for recommendations is performed
  if the search context returns at least 3 services (@Michal-Kolomanski)
- Endpoint for REST import of Resources  (@kmarszalek)

### Fixed

- Validation in the backoffice resource form (@danielkryska, @goreck888)
- Nested category breadcrumbs in BO (@kmarszalek)
- Country list order on edit provider view in BO (@kmarszalek)

## [3.35.0] 2022-04-07

### Added

- Retrieve JWT access token from refresh token
  to import Providers and/or Services (@danielkryska)

### Fixed

- Fix saving areas of activity of provider (@danielkryska)
- JMS handling of Provider messages (@kmarszalek)
- REST import for Resources and Providers (@kmarszalek)

## [3.34.1] 2022-03-31

## [3.34.0] 2022-03-22

## [3.33.0] 2022-03-07

### Added

- Missing notification about new message in bundled offers (@goreck888)
- Parameter engine_version in the body of /recommendations request (@Michal-Kolomanski)
- Management of offer bundles in Offering API (@jswk)
- Email notifications on certain offer bundle related actions (@jswk)

### Fixed

- Replace GR with EL in Schengen countries list (@danielkryska)
- Remove redundant comma in service details languages (@danielkryska)
- Fix resource subpages add to favourite button (@danielkryska)
- Fix researching resources from nth page of resources (@danielkryska)
- Don't depend on offer when determining whether a Project Item is a bundle (@jswk)
- Fix displaying statistics of the resource for executive role (@goreck888)
- Missing partial in the EGI Notebooks resource page (@goreck888)

## [3.32.0] 2022-02-18

### Added

- Strip leading and trailing whitespaces from Resource and Provider name (@kmarszalek)

### Changed

- Show 'Manage the provider/resource' button only
  when upstream set to 'eosc_registry' (@kmarszalek)
- Make a recommendation panel visible even 1 or 2
  recommended services by recommender
  do not exist in MP database. (@Michal-Kolomanski)

### Fixed

- Fix projects notifications (@danielkryska)
- Date parsing on /events endpoint in OMS API (@kmarszalek)

## [3.31.0] 2022-02-07

### Fixed

- Improper casting numerical string to a number in offer's parameters (@goreck888)

## [3.30.0] 2022-01-28

### Added

- Visual representation of statuses for providers in BO (@jarekzet)

### Changed

- Badge color for draft resources in BO (@jarekzet)
- Parameter panel_id from recommendations is always set to v1 (@Michal-Kolomanski)

### Removed

- Remove AB experiments from admin in BO (@Michal-Kolomanski)

### Fixed

- Redirection after Scientific Domain deletion in backoffice (@kmarszalek)
- Consistence of Resource/Offer order types (@goreck888)

## [3.29.1] 2022-01-28

### Fixed

- It was possible to create an order which wouldn't be propagated to Jira (@jswk)

## [3.29.0] 2022-01-13

### Added

- Extend providers with draft status (@kmarszalek)

### Changed

- Missed misspellings and typos (@goreck888)

### Fixed

- Adding providers with improper data to the resource (@goreck888)
- Clear a resource form if clicked on Preview button on an empty form (@goreck888)
- Resource's reviews counters (@goreck888)
- Providers section on the home page to not show draft or deleted (@kmarszalek)
- Contact fields visibility in the resource form on error (@goreck888)

## [3.28.1] 2022-01-05

### Fixed

- Bundle project_items don't register Jira issue_id (@jswk)

## [3.28.0] 2021-12-22

### Changed

- Improve wizard description for other order type resources (@Marcelinna)

## [3.27.0] 2021-12-13

### Changed

- Show all offer's technical parameters in a resource view (@goreck888)

### Fixed

- Logic for multiple ordering of bundle and bundled offers (@kmarszalek)
- Fix RWD CSS Styles (@jarekzet)
- Fix Offer CSS Styles on Resource view (@jarekzet)
- Fix redirect from MP to Resource dashboard in PC (@kmarszalek)

## [3.26.0] 2021-11-29

### Added

- New conversation labels, which now reflect the identity of the author (@wujuu)
- "New message" visual notifications (@wujuu)
- Project items seen in project view are now
  separated into sections based on order_type (@wujuu)
- JMS publisher for pushing information to PC (@danielkryska, @jswk)
- Push new questions to providers and resources to an outbound JMS queue (@jswk)
- Push information about resource coexistence to an outbound JMS queue (@jswk)

### Changed

- Fix RWD CSS Styles (@jarekzet)
- Move authentication to the last step of the
  Access Wizard - User Experience improvement (@danielkryska)
- Improved conversation view and styles (@jarekzet, @wujuu)
- More descriptive error when adding open access
  to the project second time - User Experience improvement (@danielkryska)
- Disabled possibility to send an empty resource's review (@goreck888)
- Clearing logic of adding offers to a project (@kmarszalek)
- Project view styles overhaul (@jarekzet)
- More intuitive labels and texts in the ordering wizard (@goreck888)

### Fixed

- Project duplication includes scientific domains associated with source (@goreck888)
- The backoffice resource preview should be displayed identically as
  resource page - improve user experience (@danielkryska)
- Store resource's parameters from an edit form
  instead of parameters stored in preview mode (@goreck888)

## [3.25.0] 2021-11-15

### Added

- Add the tags to a provider page (@danielkryska)
- Possibility to delete a provider via Provider's Component (@goreck888)

### Changed

- Extend providers with soft delete - keep
  information's for analytics purposes
  or for data recovery (@danielkryska)

### Fixed

- Bundle parameters validation (@goreck888)

## [3.24.0] 2021-11-02

## [3.23.0] 2021-10-20

### Changed

- Validation error message for multiple orders
  of the offer without any parameters (@kmarszalek)

## [3.22.4] 2021-10-15

### Fixed

- Not all mails are sent when ordering bundled offers (@jswk)

## [3.22.3] 2021-10-15

### Fixed

- Fix Resource offer bundles (@kmarszalek, @jswk)

## [3.22.2] 2021-10-12

### Added

- OpenAIRE integration for EGI Notebooks (@jswk)

### Fixed

- Fix Resource offer bundles (@kmarszalek, @goreck888, @jarekzet)

## [3.22.1] 2021-10-01

### Fixed

- Fix openssl verify certificate error (@michal-szostak)

## [3.22.0] 2021-09-30

### Added

- Button to query clear in the Backoffice (@goreck888)
- Virtual tour for new user (@lukasz-korzeniowski, @jswk, @jarekzet)

### Changed

- In mobile view max-width of page is set to 989px (@jarekzet)

### Fixed

- Include resources without offers in statistics in the executive panel (@goreck888)
- Clear query param on completion for query param activated tours (@jswk)
- Fix anchor tag url persistence in redirect
  after trying to access a forbidden resource (@wujuu)

## [3.21.0] 2021-09-23

### Added

- Extend tour capabilities

## [3.20.0] 2021-09-17

### Added

- [Ordering API] `supplied_voucher_id` project item attribute (@jswk)

### Changed

- Replace header, footer and eu information
  about financing - improvement of consistency
  between the EOSC services (@danielkryska)
- Replace 'Page not found' with new design (@jarekzet)

### Fixed

- Reindexing and update resource `order type` by offers update or remove (@goreck888)
- Default offer's `order type` correct mapping from a resource (@goreck888)
- Storing query parameters on the services page by changing filters (@goreck888)
- Graphical problems with drop down menu - My EOSC Marketplace (@jarekzet)
- RWD CSS styles (@jarekzet)

## [3.19.0] 2021-08-24

### Added

- First and last name to Ordering API project owner (@michal-szostak, @jswk)
- Storing resource query parameters by visiting the comparison page (@goreck888)

### Changed

- Migrate Scientific Domains to the listed
  in EOSC Profiles documentation - improve
  consistency between services (@danielkryska)

### Fixed

- Correct ProjectItem's created date label display (@jswk)
- Proper displaying questions in the resource opinion form (@goreck888)
- Service owners cannot edit categories
  in the backoffice view when service upstream is other than MP (@wujuu)
- Disable reloading search autocomplete list after click on its element (@goreck888)
- Keep search input after redirect from autocomplete (@goreck888)
- Fix display of modals that are shown after failed form validation (@wujuu)
- Fix incorrect classification value on PC sync - better User Experience (@danielkryska)
- Alphabetical sorting by name for the Resources (@kmarszalek, @goreck888)
- Fix new resource preview error - show default eosc icon,
  imporved admin experience (@danielkryska)
- CSS styles (@jarekzet)

## [3.18.0] 2021-08-16

### Added

- SSO basic functionality (@wujuu)

### Fixed

- Provider section in search autocomplete redirects to the provider's page (@goreck888)
- Set `Other` target user at the end of target user list (@goreck888)
- Add missing connection from Community MP to Offering API
  in API Docs overview image (@abacz)
- Allow to create an offer in `ordering_configuration` panel when none exists (@goreck888)
- Secure the public service endpoints when it's deleted or it's draft (@danielkryska)
- Fit a map not aligned to a parent element - the
  all countries in the service site map
  should be visible (@danielkryska)
- Fix the provider backoffice form - better User Experience (@danielkryska)

## [3.17.0] 2021-07-27

### Added

- OMS trigger basic authentication (@jswk)
- API authorization token reveal by "Show token"
  button on the `api_docs` page (@goreck888, @jarekzet, @kmarszalek)
- Resource provider can navigate to the Provider Component
  from the Provider Presentation Page (@kmarszalek)
- Extended API documentation (@jswk)

### Changed

- Enhance the Ordering API OMS trigger (@jswk)
- API authorization token can now only be revoked by regenerating it (@jswk)
- `api_docs` page is available for unlogged user (@goreck888)
- All references to `eIC` are changed to the `EOSC Registry` (@goreck888)

### Fixed

- Don't display opinions for unpublished resources on the home page (@goreck888)
- Show a tree structure of scientific domains to choose in the project form (@goreck888)

### Security

- Don't allow to authorize as a user with revoked token (@jswk)

## [3.15.0] 2021-06-28

### Added

- Message author's and project owner's UID field in the Ordering API (@jswk)
- Internal vocabularies management panel in the backoffice (@goreck888)

### Changed

- Improve consistency between Marketplace provider
  and Provider Component provider form and
  data model - improvement of User experience (@danielkryska)
- Provider group OMS visibility now depends
  on service's resource_organisation instead of on providers (@jswk)

### Fixed

- Don't leak sensitive OMS fields in Offering API (@jswk)
- Forms for questions about providers/resources are working properly (@goreck888)
- Ability to clear a choice field in the forms (@goreck888)

## [3.14.0] 2021-06-11

### Added

- Possibility to import vocabularies via PC REST API (@goreck888)

### Changed

- From now after click "Stop showing in the MP"
  on the resource page, offers aren't deleted (@goreck888)
- Resource organisation and resource providers
  are separated in the comparison's and Project Item's views (@goreck888)
- Remove empty filter parameters in resources search, which makes urls shorter (@goreck888)

## [3.13.1] 2021-05-28

## [3.13.0] 2021-05-28

### Added

- OMS configuration on offer creation and update (@jswk)

### Changed

- Remove order target field from Resource. It is configurable on Offer only now (@jswk)
- For an Offer, an empty order URL doesn't imply internal ordering (@jswk)
- More consistent form behaviour for ordering configuration (@jswk)

### Removed

- Offer webpage field (@jswk)

### Fixed

- Improve consistency of exemplary domains in form hints (@jswk)
- Validation of multiselect parameter configuration in offers management (@goreck888)

## [3.12.0] 2021-05-19

### Added

- Resource provider can navigate to the Provider Component
  from the Resource Presentation Page (@kmarszalek, @jarekzet)
- Resource provider can navigate to the ordering
  parameters management from the
  Resource Presentation Page (@kmarszalek, @jarekzet)

### Fixed

- Change img background at `/backoffice/providers/<id>`
  from black to transparent on resize (@danielkryska)
- Add error note on a scientific domain with services deletion (@danielkryska)
- Change error message at order summary to general - better UX (@danielkryska)
- Mail delivery for orderable offers (@jswk)
- Editorial rights for providers are consistent with established editing policy (@kmarszalek)

## [3.11.1] 2021-05-11

### Changed

- Upgrade rails to 6.0.3.7 (@jswk)

## [3.11.0] 2021-04-29

### Added

- Reference API for MP orders handling (@wujuu, @jswk)
- OMS representation (@wujuu)
- Message author_role and scope (@jswk)
- ProjectItem user_secrets (@jswk)
- Events representation (@wujuu)
- Ordering API endpoints v1 (@wujuu)
- Favourite Resources for logged user (@kmarszalek, @jarekzet)
- Favourite Resources for unlogged user (@goreck888, @jarekzet)

### Changed

- Generalize ProjectItem status (@jswk)

### Fixed

- Default upstream source setting for REST
  and JMS importers in the Provider model (@goreck888)
- Provider mapping errors handling in REST and JMS importers (@goreck888)
- Resource Organisation field is required for creating a resource (@kmarszalek)

## [3.10.0] 2021-04-01

### Changed

- Improved visualisation for the resources
  recommended by the MP recommendation engine (@kmarszalek, @jarekzet)
- Upgrade rails to 6.0.3.6 (@jswk)

### Fixed

- Fix imported resources rendering for markdown (@michal-szostak)

## [3.9.0] 2021-03-17

### Added

- Representation of the Resource Organisation
  and Resource Providers in the Resource views (@kmarszalek, @jarekzet)
- Functional recommendation enhancements
  for the sake of better user experience (@wujuu)
- Removal of duplicated provider entries
  in the Resource Provider field in the MP (@kmarszalek)
- Feature highlight opinions panel in the admin section (@goreck888)
- `Internal ordering` checkbox in offer's form (@goreck888)
- Extend finding resource in main searchbar including providers (@danielkryska, goreck888)

### Changed

- `Provided by` field in `Popular resources`,
  `Suggested compatible resources`
  and `Recently added resources`
  to `Organisation` (@kmarszalek, @jarekzet)
- Geographical availabilities in the resource details view
  are links to filters now (@goreck888)
- Categories imported from Provider's component
  as `categories` instead of `pc_categories` (@goreck888)
- Content order of the Provider's details view (@kmarszalek, @jarekzet)
- Recommendation API adjustments (@danielkryska)

### Fixed

- Filtering by providers includes both
  `resource_organisation` and `providers` associations (@goreck888)
- Displaying synchronization issues (if any occurs)
  in resource page for `data_administrators` (@goreck888)
- Conditions to get external ordering of resource (@goreck888)
- Internal ordering statistics in executive panel (@goreck888)
- Fix showing _Other_ category in search bar select box on HOME page (@michal-szostak)
- Fix ordering of search bar select box (Other always at the bottom) (@michal-szostak)
- Redirect non existent categories url to `/services` (@michal-szostak)

## [3.8.0] 2021-03-03

### Added

- Highcharts scalability for the resource and provider views (@kmarszalek, @jarekzet)

### Changed

- Geographical availabilities order in the Resource details view (@kmarszalek, @jarekzet)
- Title of section `Related resources` instead
  of `Suggested compatible resources`  in `details`
  and `opinions` page (@goreck888)
- Statistics in executive panel counting resources
  grouped in access types and MP ordering/No MP ordering (@goreck888)

### Fixed

- Differences in the behaviour of the offer UI and API (@kmarszalek)
- Show no parameters information in `ordering_configuration`
  page and in backoffice (@goreck888)

## [3.7.1] 2021-02-26

### Fixed

- Rake `import:providers` abort when invalid provider data received (@goreck888)

## [3.7.0] 2021-02-19

### Added

- API for Resource Offers management v1 (@wujuu)
- OpenAPI (swagger) documentation (rswag gem) (@wujuu)
- User token authentication for the MP API (simple_token_authentication gem) (@wujuu)
- Possibility to generate token for the MP API (UI and logic) (@wujuu, @jarekzet)
- Dedicated panel for Data Administrator role
  for adding/editing offers and its parameters (@goreck888)
- Dedicated views for Data Administrator's panel (@JanKapala, @jarekzet)
- Database serialization task for recommender system
  (rake - recommender::serialize_db) (@wujuu)
- Resource Preview for the providers aligned
  with the layout of Resource Presentation Page (@goreck888, @jarekzet)
- New provider's view (@kmarszalek, @jarekzet)
- New information fields in the Provider model (@goreck888)
- Providers import task (rake import:providers) (@goreck888)

### Fixed

- A/B testing framework issues in unit tests (rspec, split) (@kmarszalek)
- Recommendations removed from the backoffice resource list (@JanKapala)
- Minor Offers API bugs and cosmetic content changes (@wujuu)

## [3.6.0] 2021-01-27

### Changed

- Replace will_paginate with pagy gem (@goreck888)
- Move from deprecated `service` API to `resource` API in Providers component (@goreck888)

### Fixed

- Filter Provider location, rename to Resource availability (@kmarszalek)

## [3.5.0] 2021-01-15

### Added

- More fields to the comparision view (@kmarszalek)

### Changed

- Footer content (@goreck888)
- Footer align with EOSC Portal (@kmarszalek)
- TRL field view on the service details page (@kmarszalek)

### Fixed

- Filter save by breadcrumbs navigation test (@goreck888)
- Filter Provider location to use geographical_availabilities (@kmarszalek)
- ActiveStorage analysis and purge queues in sidekiq configurations (@goreck888)

## [3.4.0] 2020-12-22

### Added

- Create Simple Recommender Service (@JanKapala)
- Create two versions of "Recommended results"
  section on the search result page,
  managed by the split gem (@JanKapala)

### Changed

- Adapt old tests to the new "Recommended results" section (@JanKapala)

### Fixed

- Remove parameters in default offer(@goreck888)

## [3.3.0] 2020-12-11

### Added

- Add fast_gettext, gettext_p18_rails, gettext, ruby_parser gems (@JanKapala)
- Mark missing translations with `-# TODO: missing translation` (@JanKapala)
- Mark i18 dynamic translations with `-# TODO: refactor dynamic translation` (@JanKapala)
- Add configuration of PO files
- Whitelabel gettext support (@wujuu)
- Resources api tests (@goreck888)
- View components (@goreck888)

### Changed

- Replace i18 static translations in views with gettext (@JanKapala)
- Replace part of i18 dynamic translations in views with gettext(@JanKapala)
- Replace direct html strings with gettext translations in views (@JanKapala)
- Refactor html injection via i18 translation into regular hamls  (@JanKapala)
- Log level in production environment to info (@goreck888)
- Refactor serivce details display (@wujuu)

## [3.2.0] 2020-11-20

### Added

- Add and configure split gem (@goreck888)
- Errored status for imported resources (@goreck888)

### Changed

- Backoffice front-end mods (@jarekzet)

### Fixed

- Popular resources (@goreck888)
- Displaying service details tour on project_item page (@goreck888)
- Change status of resource to draft via jms (@goreck888)

## [3.1.1] 2020-11-16

### Fixed

- Services api (@goreck888)

## [3.1.0] 2020-11-13

### Added

- missing tests for comparison view (@goreck888)
- missing tests for create/update default offer by create/update resource (@goreck888)
- Default resource logo if not set (@goreck888)
- Tours (@michal-szostak)
- JIRA collector button (@michal-szostak)
- Remove element for array inputs (@goreck888)

### Changed

- Improved README readability and accessibility (@JanKapala, @wujuu)
- Resource form fields sort similar as PC (@goreck888)
- missing `service` to `resource` texts in popups and messages (@goreck888)

### Fixed

- Added missing `phone` field to contact forms (@goreck888)
- `rake dev:prime` task (@goreck888)
- Better parsing error handling in jms-subscriber (@goreck888)

### Security

- Allow ssl secured connection in jms (@goreck888)

## [3.0.0] 2020-10-23

### Added

- Links for EOSC Portal social media (@goreck888)
- Service order type visibility and filter (@goreck888)
- Missing breadcrumbs and page titles (@goreck888)
- new url fields in service model (@goreck888)
- new missing multiselect fields in service model (@goreck888)
- pc_categories and pc_platforms near the internal entities (@goreck888)
- missing eid for scientific_domains and target_users(@goreck888)
- synchronized_at field for pc_create_or_update (@goreck888)
- Handling eIC services ids in mp (@goreck888)
- New resource presentation page (@michal-szostak)
- UPCASE languages in import:eic task (@michal-szostak)
- `internal` field for offers and project_items (@goreck888)
- links for tags and emails in details view (@goreck888)
- authorized import:eic by token as parameter (@goreck888)

### Changed

- Sidebar links section name change from 'support' to 'links' (@goreck888)
- information texts in service ordering page (@goreck888)
- `service_type` to `order_type` in service and offer (@goreck888)
- `tutorial_url` to `training_information_url` in service model (@goreck888)
- Service `title` to `name` (@goreck888)
- name of research area model to scientific domain (@goreck888)
- `languages` to `language_availability` in service model (@goreck888)
- `target_group` to `target_user` in service model (@martaswiatkowska)
- Added field resource_organisation(main provider) (@martaswiatkowska)
- Refactor contact fields to new model `Contact` (@goreck888)
- Refactor related services (@goreck888)
- handling errors with logo downloading in importers (@goreck888)
- Hide default offer (@goreck888)
- Update default offer through service (@goreck888)
- New order_type mapping (@goreck888)
- service to resources in the mp content (@goreck888)
- hide visibility of single offer but allow to edit parameters (@goreck888)

### Removed

- tagline and unnecessary offer titles in ordering form (@goreck888)

### Fixed

- Added missing homepage graphics (@jarekzet)
- instance badge display on backoffice section (@goreck888)
- contact form tab layout modifications (@jarekzet)
- Service preview (@goreck888)
- Duplicated "sort" ids on services page (@goreck888)
- rdt task (@martaswiatkowska)
- Show welcome popup depending on database user information, not cookies (@goreck888)
- Tab links in the home page (@jarekzet)
- Fix js test (@martaswiatkowska)
- Fixed autocomplete service name displayng (@martaswiatkowska)
- languages and geographical_availabilities display (@martaswiatkowska)
- displaying services on search (@martaswiatkowska)
- date style in service details in "Maturity Information" (@michal-szostak)
- language concatenation and header naming in service details (@michal-szostak)
- comparison view (@goreck888)
- parameters in offers (@goreck888)
- service sidebar and details titles `translation-missing` error (@goreck888)
- displaying categories as tree in the sidebar (@goreck888)

### Security

- Update rails to 6.0.3.2 (@goreck888)

## [2.11.0] 2020-06-09

### Added

- Research areas and categories of user interests (@goreck888)
- Subscription mechanism for new added services (@goreck888)
- Subscriber for eic messages (@martaswiatkowska)
- Use overmind instead of foreman if present in the classpath (@mkasztelnik)

### Changed

- Updated nodejs to version 10.19.0

### Security

- Updated jquery to version 3.5.1
- Updated puma to version 4.3.5
- Updated websocket-extensions (ruby) to version 0.1.5
- Updated websocket-extensions (js) to version 0.1.4

## [2.10.3] 2020-05-27

### Added

- Recaptcha error if not validated (@martaswiatkowska)
- instance badges (@goreck888)
- `robots.txt` depending on instance (@goreck888)

### Fixed

- Empty service phase and service type in comparison view (@goreck888)
- Custom page titles in MP pages (@goreck888)
- Popular services section based on popularity ratio (@goreck888)
- Data of project creation (@martaswiatkowska)
- Project fields length validation (@martaswiatkowska)
- Links to categories in footer (@goreck888)

## [2.10.2] 2020-05-20

### Added

- Recaptcha in project form and service ordering (@goreck888)

### Fixed

- Display empty offer parameters as not correctly validated (@goreck888)

## [2.10.1] 2020-05-12

### Fixed

- Places visualisation (@martaswiatkowska)

## [2.10.0] 2020-05-12

### Added

- White label customization for development (@michal-szostak)
- Send analytics to PC component by matomo (@goreck888)
- Visualization of places (@martaswiatkowska)
- Views counter taken from Google Analytics (@goreck888)

### Changed

- Unification of top links comparing with Portal (@goreck888)
- Updated JEST version (@martaswiatkowska)

### Fixed

- Fix moving offer parameter up and down (@mkasztelnik)
- Fix `dev:prime` after introducing offer parameters (@mkasztelnik)
- Fix counter for research area filter (@mkasztelnik)
- Highlights show when at least 3 signs in query (@goreck888)
- Fix datepicker styling (@goreck888)

## [2.9.1] 2020-04-02

### Fixed

- eIC import error handling (@goreck888)

## [2.9.0] 2020-04-01

### Added

- Version import (@martaswiatkowska)
- Service comparison feature (@goreck888)

### Changed

- DesignSystem home page implementation(@abacz, @jarekzet)

### Fixed

- Displaying empty links in service details (@goreck888)
- Autocomplete element styles (@martaswiatkowska)

## [2.8.1] 2020-03-30

### Changed

- Description of ordered services (@martaswiatkowska)

## [2.8.0] 2020-03-12

### Added

- Automatic offer creating by services import (@goreck888)
- Information about offers statuses in the backoffice (@goreck888)
- Offers to autocomplete (@martaswiatkowska)
- Offers to search (@martaswiatkowska)

### Changed

- Text label by offer selection in the first step of service ordering (@goreck888)
- Rack and linked gems update (@goreck888)
- Use category user used to enter the service in breadcrumbs (@mkasztelnik)
- Portal link description from `Info` to `Portal Home` (@goreck888)
- User interface for defining offer parameters insead of pure JSON
  (@mkasztelnik, @martaswiatkowska, @goreck888)

### Fixed

- Keep filters and query by using breadcrumbs to go back to the services view (@goreck888)
- Offence detected by new version of rubocop (@goreck888)
- Reverse order of statuses and fix automatic
  scroll in project/service messages (@goreck888)

### Security

- Update dependencies (@goreck888)

## [2.7.3] 2020-02-28

### Fixed

- Redirects for modals which don't have html view (@goreck888)

## [2.7.2] 2020-02-25

### Fixed

- Truncate long headers and description in homepage sections (@goreck888)
- i18n labels in the backoffice service view (@goreck888)

## [2.7.1] 2020-02-21

### Fixed

- Back to the old schema for json services api (@goreck888)

## [2.7.0] 2020-02-20

### Added

- Customization for translation files (@goreck888)
- Customization for scss files (@michal-szostak, @mkasztelnik)
- Lead section error box displayed to admin user (@martaswiatkowska)

### Changed

- Template unification for all modals (@goreck888)
- Update outdated `playground` description and
  replace it with `designsystem` section (@mkasztelnik)
- Refactor translation files (@goreck888)

### Removed

- Static help removed in favour of help stored in DB (@mkasztelnik)
- Remove outdated filter variables from service index views (@mkasztelnik)

## [2.6.3] 2020-02-18

### Fixed

- Displaying archived project status (@martaswiatkowska)

## [2.6.2] 2020-02-13

### Fixed

- Show menu on small devices (@mkasztelnik)

## [2.6.1] 2020-02-06

### Fixed

- service_counter rake task (@goreck888)

## [2.6.0] 2020-02-05

### Added

- Add static pages for design system and UI documentation (@mkasztelnik)
- Comment changes in jira propagate to mp (@martaswiatkowska)
- Dynamic help sections visible currently only for admin (@mkasztelnik)
- Service information for a monitoring tool through `api/services` (@goreck888)
- Customization of learn more and use case sections by admin (@martaswiatkowska)

### Changed

- Move research area and category logos to active storage (@mkasztelnik)
- Refactor homepage partials (@mkasztelnik)
- Services search view refactoring and unification with backoffice view (@goreck888)
- Webpack entry structure (@martaswiatkowska)
- Sidebar in the service view generic rendering (@goreck888)
- Popular services main page section based on number of orders (@goreck888)

### Removed

- Remove not used `CartPolicy` class (@mkasztelnik)

### Fixed

- change html tag to pure conversation
  URL in text based emails (@martaswiatkowska)

## [2.5.1] 2020-01-14

### Fixed

- Rollback to `rack` 2.0.7. New version
  is not compatible yet with `redis-rack` (@mkasztelnik)

## [2.5.0] 2020-01-13

### Added

- Statistics for executive user group (@mkasztelnik)
- Copy offer details to project item while placing order (@mkasztelnik)
- Loader/cog after filter select (@martaswiatkowska)
- Integration with xGUS helpdesk (@goreck888)

### Changed

- Disable visibility of `input` type attribute on the offer view (@goreck888)
- Displaying label on project_item view Orderable date (@martaswiatkowska)
- Upgrade to rails 6 (@mkasztelnik)
- Report technical problem button styling (@jarekzet)

### Security

- Updated dependencies (@martaswiatkowska)
- Fixed security vulnerabilities in gemfile (@martaswiatkowska)

## [2.4.0] 2019-12-12

### Added

- Sort offers by creation date (@mkasztelnik)
- Tooltips in the project view in project items status dot (@goreck888)

### Changed

- Changes styling on checkout - Technical configuration tab (@jarekzet)
- Hide parameters section when there is not parameters (@martaswiatkowska, @mkasztelnik)
- Don't register internal messages (@mkasztelnik, @martaswiatkowska)
- Move test services generation from `db:seed` to `dev:prime` (@mkasztelnik)
- Merge Filterable and Searchable into one module Searchable (@goreck888)
- ProjectItem rating questions customization by offer type (@goreck888)
- Offer view unification (@jarekzet)
- New statuses labels displayed on timeline (@martaswiatkowska)
- Activate_message are send in mail (@martaswiatkowska)
- FAQ section content (@goreck888)
- Children research areas view in backoffice (@goreck888)
- Content and naming of service details in the project items view (@goreck888)

### Removed

- Remove playground section (@mkasztelnik)
- Duplicates of ids and questions in FAQ (@goreck888)
- Remove service description index from DB (@mkasztelnik)

### Fixed

- `dev:prime` task migrations update (@goreck888)
- Return nil to jira if service doesn't have category (@martaswiatkowska)

## [2.3.0] 2019-11-25

### Added

- EOSC logo update (@bwilk)
- Catalog can be added to project (@martaswiatkowska)
- Project_new_message mails content (@martaswiatkowska)
- Information step to ordering path (@martaswiatkowska)
- Use service type as default order type while seeding db (@mkasztelnik)
- Offer type to the project and offer selection views (@goreck888, @jarekzet)
- Add help static page with example help accordion (@mkasztelnik)
- Additional information to summary step (@martaswiatkowska)

### Changed

- Internal server error message (@goreck888)
- Anonymous user can enter service offer selection section (@mkasztelnik)
- Service access button (@martaswiatkowska)
- Services can be added to project multiple times if offer has parameters (@martaswiatkowska)
- Service and offer type enum values (@goreck888)
- Service ordering summary step unification (@goreck888)
- Anonymous user can enter information step (@martaswiatkowska)
- Project selection was moved to last service order step (@mkasztelnik)
- Order configuration step is shown when offer is voucherable or has properties (@mkasztelnik)
- Improve order wizard naming (@mkasztelnik)
- Highlights in search from bold to mark (@goreck888)
- Main page greeting change (@goreck888)
- Move `Service.connected_url` to `Offer.webpage` (@mkasztelnik)
- Order path styling (@jarekzet)
- Offer type required (@martaswiatkowska)
- "Technical parameters" label to "Parameters" (@goreck888)

### Fixed

- Active Order button in service preview (@goreck888)
- Cancel order link redirect for non logged-in user (@goreck888)
- Research area links at a service pane apply the filter (@goreck888)

## [2.2.3] 2019-11-19

### Changed

- Main page greeting change (@goreck888)

## [2.2.2] 2019-11-08

### Fixed

- EIC import fix - skipping services which don't validate properly (@michal-szostak)

## [2.2.1] 2019-10-31

### Fixed

- Url validation (@martaswiatkowska)

## [2.2.0] 2019-10-18

### Added

- Filtering by upstream source in the backoffice (@goreck888)
- Add marketplace service preview in the backoffice (@mkasztelnik, @goreck888)
- Service unverified but published state (@mkasztelnik)
- Multi checkbox filters search (@mkasztelnik)
- Filters autoreload (@martaswiatkowska)
- Project creation time default (@martaswiatkowska)
- Flag to set default upstream when importing from EIC (@michal-szostak)
- Ask a service question for non-signed in users with re-captcha(@goreck888)
- All filters are expanded by default, state is stored in cookie (@mkasztelnik)
- Filter titles in active filters (@goreck888)
- Propagate Project info update to jira (@martaswiatkowska)
- Filter unnecessary customer typology fields (@martaswiatkowska)

### Changed

- Service's status is preserved when updating services during EIC import (@michal-szostak)
- Cleanup and refactoring for service browsing specs (@mkasztelnik)
- UI Fixes and upgrades (@jarekzet)
- Show first project services when after entering "My projects" section (@mkasztelnik)

### Removed

- Remove category `services_count` (@mkasztelnik)
- Remove unnecessary logs in js console(@goreck888)

### Fixed

- EOSC Portal component titles at the top bar (@bwilk)
- Hide scrollArrow on scroll event (@goreck888)
- EIC import when existing provider has the same name as imported one (@michal-szostak)
- Rescue errors in eic import (@martaswiatkowska)

## [2.1.6] 2019-10-11

### Fixed

- Fix attribute input validation (@martaswiatkowska)

## [2.1.5] 2019-10-09

### Fixed

- Fix IID in projects (@michal-szostak, @martaswiatkowska)

## [2.1.4] 2019-09-20

### Changed

- Category and Research Area name uniqueness is parent scoped (@mkasztelnik)

### Fixed

- Services descriptions in 'Popular services' section at Home Page (@bwilk)

## [2.1.3] 2019-09-10

### Added

- Filtering by upstream source in the backoffice (@goreck888)

### Fixed

- Display root categories in the main page (@goreck888)

## [2.1.2] 2019-09-04

### Fixed

- Removed uniqueness constraint on user email (@bwilk)

## [2.1.1] 2019-08-30

### Changed

- Content change at the home page (@bwilk)

## [2.1.0] 2019-08-30

### Added

- Add new field helpdesk_email in the service model (@goreck888)
- Services sort by their status in the backoffice (@goreck888)

### Changed

- Move project create logic from controller to service (@mkasztelnik)
- Reuse `Project::Authorize`concern in project related controllers (@mkasztelnik)
- Project services (`ProjectItem`) id changed to project scoped (@mkasztelnik)
- Rename corporate_sla_url field to sla_url in services (@goreck888)
- Use project details partial on service order configuration step (@mkasztelnik)
- Apply a new view and functionalities of the start page (@jarekzet, @goreck888)
- Rename buttons for creating new platforms,
  providers and categories in the backoffice (@goreck888)
- Disabled css animations in the test environment (@goreck888)

### Removed

- Affiliation model removed (@mkasztelnik)
- Remove terms_of_use field from the service model and forms (@goreck888)

### Fixed

- Display choices.js in the owners multiselect field in the new service form (@goreck888)
- Styling in the e-mails field in the new service form (@goreck888)
- Typo in archive project flash type fixed (@mkasztelnik)
- Uniqueness of names in the platforms,
  categories, providers and research areas (@goreck888)
- Email validation in contact_emails field (@goreck888)

## [2.0.1] 2019-08-13

### Fixed

- Showing only published services at the homepage

## [2.0.0] 2019-08-06

### Added

- Service owner can edit service draft and service offer drafts (@mkasztelnik)
- Task for importing service data from eIC (@michal-szostak)
- Selective import of services from eIC based on ID (@michal-szostak)
- Auto select project when adding service to project from project view (@mkasztelnik)

### Changed

- Country of customer and country of collaboration fields (@goreck888)
- Country fields transfer to jira issues (@goreck888)
- Create project copy (@mkasztelnik)
- Conversation to project (@martaswiatkowska)
- Project item view is split into details and conversation (@mkasztelnik)
- Refacotoring of ordering - split project details in fragments (@bwilk)
- Redirection to a service upon choice made by autocomplete in search bar (@bwilk)
- Reimplemented filters and categories after creating indexes in Elasticsearch (@bwilk)
- Expand all projects on projects index view (@mkasztelnik)
- Improvements for project box views (@mkasztelnik)
- Project card redesigned (@mkasztelnik)
- Move ResearchArea association from project item to the project
- Content of mail templates by voucher accept (@goreck888)
- Reimplemented sending messages to providers (@martaswiatkowska)

### Removed

- Project filter removed from projects index view (@mkasztelnik)
- Affiliations were removed from all views (@mkasztelnik)

### Fixed

- Fixed showing projects with empty countries of partnerhip list (@bwilk)
- Wrong redirection after logging in while browsing the portal (@bwilk)
- Disabled possibility to add offers in drafts (@goreck888)
- Vulnerabilities alerts (@martaswiatkowska)
- Project migration task when JIRA issues has been deleted (@michal-szostak)

## [1.12.0] 2019-06-17

### Added

- Clear search button in the search bar (@bwilk, @abacz)

### Changed

- Redirection to a service upon choice made by autocomplete in search bar (@bwilk)
- Reimplemented filters and categories after creating indexes in Elasticsearch (@bwilk)

### Fixed

- Blocked access to the draft service via direct link
- Category and filter counters (@bwilk)
- Hierarchical filters deactivation buttons (@bwilk)
- Choice of "best match" sorting strategy after search (@bwilk)
- Maintaining sort order when filters are applied (@bwilk)
- Redirection to project edit view on project creation failure while ordering (@bwilk)

## [1.11.1] 2019-06-05

### Fixed

- fixed button dismiss action

## [1.11.0] 2019-06-04

### Added

- Cookie policies consent popup (@mkasztelnik)
- Project details view (@martaswiatkowska)
- Master / sub issue jira integration
- jira master / sub issue migration rake task

### Changed

- Improve empty project description (@mkasztelnik)
- Improve collapse / expand all behaviour for filters (@michal-szostak)
- Move additional_information from project_item to project (@martaswiatkowska)

### Removed

- Remove rating filter from the view until we have enough ratings to show it (@mkasztelnik)
- Remove default project creation (@mkasztelnik)
- Remove duplicated project fields from project-item (@martaswiatkowska)

### Fixed

- Don't add `+` instead of space to query value during filtering (@mkasztelnik)
- Showing draft services on search in backoffice (@martaswiatkowska)
- Validation logo format (@martaswiatkowska)

## [1.10.0] 2019-05-13

### Added

- Added tagline to elasticsearch index (@martaswiatkowska)

### Changed

- Research area filter changed to hierarchical and multi-select (@mkasztelnik)
- Rename `ServiceCategory` model to `Categorization` (@mkasztelnik)
- Autocomplete routing (@martaswiatkowska)
- Fields weights in elasticearch (@martaswiatkowska)

### Fixed

- Unescape query string while showing it to the user (@mkasztelnik)
- Multiplication of parameter q in autocomplete url(@martaswiatkowska)

## [1.9.0] - 2019-05-06

### Added

- Tracking code for Hotjar (@abacz)

## [1.8.1]- 2019-04-26

### Fixed

- Don't close already opened filter in test (@mkasztelnik)
- Don't duplicate results when service belongs to e.g. 2 selected in filter
  providers (@mkasztelnik)

## [1.8.0] - 2019-04-18

### Added

- search autocomplete (@martaswiatkowska)
- Highlights on main search (@martaswiatkowska)
- "collapse all" for service filters (@goreck888)
- "looking for" header in search (@goreck888)
- Controller for active filters (@goreck888)
- Counter in services view (@goreck888)

### Changed

- ruby and js dependencies upgraded (@mkasztelnik)
- Project item attributes refactored (@mkasztelnik)
- Fix reset services page after change number of items and after category change(@goreck888)
- `SO-1` jira field changed from url to json (@mkasztelnik)
- `rubocop-rails` gem was renamed to `rubocop-rails_config` (@mkasztelnik)
- Site width 1180px
- Shadow box for service header
- Yellow bullets and arrows in sidebar lists
- All services link moved above the category list
- Autocomplete content are serve only from ajax request (@martaswiatkowska)
- View of services navigation bar (@goreck888)

### Fixed

- Link to all services should contain filter params (@mkasztelnik)
- Use searchkick reindex in setup instead of elasticsearch import (@martaswiatkowska)
- Show 404 error page when affiliation is not found (@mkasztelnik)
- Use custom error pages with webpage layout in production environment (@mkasztelnik)
- Fix bug with JIRA issue creation (attribute mapping to SO-1) (@michal-szostak)
- Remove std out/err logs from test suite output (@mkasztelnik)
- Fix show opinions for open access services (@mkasztelnik)
- Fix authorising affiliation from user affiliations, not affiliations at all (@goreck888)

## [1.7.0] - 2019-04-01

### Added

- Link to the tutorial of creating attributes in backoffice (@goreck888)
- External ID input to backoffice provider's form (@michal-szostak)
- External import task (@michal-szostak)
- Initial implementation of usage Searchkik (@martaswiatkowska)

### Changed

- Filters refactored and moved into `Service::Filterable` concern (@mkasztelnik)
- Filters cleared when user type new query (@mkasztelnik)
- Filters not cleared when changing category (@mkasztelnik)
- Button styling in backoffice provider form (@michal-szostak)

### Removed

- Remove terms and conditions from service order confirmation view (@mkasztelnik)

### Fixed

- Show accept terms of use only when terms are given for the service (@mkasztelnik)

## [1.6.0] - 2019-03-18

### Added

- OfferType field in jira (@martaswiatkowska)

### Changed

- Improvements in backoffice service form (@martaswiatkowska)

### Removed

- Remove unused `orders` and `order_changes` tables from `db/schema.rb` (@mkasztelnik)

### Fixed

- service creation bug (@martaswiatkowska)
- integer and range validation bug (@michal-szostak / @martaswiatkowska)

## [1.5.1] - 2019-03-15

### Fixed

- Fix infinitive loop while updating main service category (@mkasztelnik)

### Security

- Rails upgraded with fixes for: CVE-2019-5418,
  CVE-2019-5419 and CVE-2019-5420 (@mkasztelnik)

## [1.5.0] - 2019-03-06

### Added

- Offer status (@martaswiatkowska)
- markdown rendering in offer's description (@goreck888)
- Offers parameters in backoffice - initial (@martaswiatkowska)
- Order Target field to Service (@michal-szostak)
- Passing of Order Target field to JIRA (field `SO-ServiceOrderTarget`) (@michal-szostak)

### Fixed

- Date and time display in order history

## [1.4.1] - 2019-02-28

### Fixed

- Small view error in my order detail page

## [1.4.0] - 2019-02-26

### Added

- voucher_id in aod_voucher_accepted email (@kmarszalek)
- voucher_id updates from jira (@michal-szostak)
- `elasticsearch` version added to `.tool-versions` file (@mkasztelnik)
- Offer type (`normal`, `open_access`, `catalog`) with service type taken as
  default (@mkasztelnik)
- Offer can be selected from `service#show` (@mkasztelnik)
- Date attribute `min` and `max` validation (@mkasztelnik)
- voucher_id display in project items's details (@michal-szostak)
- Add `Attribute::QuantityPrice` (@mkasztelnik)

### Changed

- Change service phase values into keys (@mkasztelnik)
- Change names of buttons and headers (@goreck888)
- Changes in aod_voucher_accepted mails and new mail sended after rejection (@martaswiatkowska)
- Change styles for project item details (@jarekzet)

## [1.3.0] - 2019-02-11

### Added

- Searchable backoffice services index view (@mkasztelnik)
- Hint to url inputs in service edit view (@kmarszalek)

### Changed

- Offers displaying on backoffice and portal view (@martaswiatkowska)
- Height of the textarea in the ofers form (@martaswiatkowska)
- Phase to select on service edit view (@kmarszalek)
- Phase to enum in Service model (@kmarszalek)

## [1.2.1] - 2019-01-30

### Added

- "about Marketplace" static page (@goreck888)

### Changed

- External Sources EID type has been changed to string (@michal-szostak)

### Fixed

- ProjectItem details view crash for open access services (@michal-szostak)
- Order mailing (@michal-szostak)

## [1.2.0] - 2019-01-29

### Added

- User needs to select "Research area" while ordering service (@mkasztelnik)
- Add voucher support in service ordering (@michal-szostak)
- Basic CRUD for backoffice Research areas (@mkasztelnik)
- Basic CRUD for backoffice Categories (@mkasztelnik)
- New custom fields for voucher in jira (@martaswiatkowska)
- Basic CRUD for backoffice Providers (@mkasztelnik)
- Basic CRUD for backoffice Platforms (@mkasztelnik)
- Voucher styling (@jarekzet)
- Vouchers emails (@martaswiatkowska)
- External Sources information for services (@michal-szostak)

### Fixed

- RWD for offer selection (@jarekzet)
- Show `*` near order research area field, show errors when research area is not
  selected (@mkasztelnik)
- Remove shell command invocation in one of the test (@mkasztelnik)

## [1.1.0] - 2019-01-18

### Added

- Breadcrumbs for Admin and Back office sections (@mkasztelnik)
- Add `service_portfolio_manager` role (@mkasztelnik)
- Possibility of adding offers to the services (@martaswiatkowska)
- `SO-ProjectName` to issue created in JIRA (@michal-szostak)
- Active filter list & remove in filter sidebar (@michal-szostak)
- Status to service (@martaswiatkowska)
- Add JIRA mapping for `CP-UserGroupName` and `CP-ProjectInformation` (@michal-szostak)

### Changed

- Unify Back office and Admin layout navbars (@mkasztelnik)
- Service can have many owners, owners can see but not modify owned services (@mkasztelnik)
- Category counter cache takes into account service status (@mkasztelnik)

### Fixed

- Corrected typos in terms and conditions hint (@mkasztelnik)

## [1.0.0] - 2018-12-20

### Added

- Basic application structure and configuration (@mkasztelnik)
- Service model, simple index and show pages integrated with elasticsearch (@mkasztelnik)
- Initialization of elastic search indexes on application setup (@michal-szostak)
- Sentry integration (@mkasztelnik)
- Profile page with basic info and
  unauthenticated user redirection (@martaswiatkowska @jswk)
- Pundit for user authorization (@mkasztelnik)
- ENV variables to configure checkin URLs and root application URL (@mkasztelnik)
- Custom git hooks for checking code syntax
  via RuboCop and commit
  message formatting (@michal-szostak)
- Custom git commit message template (@michal-szostak)
- Redirect user into `/` after checkin login failure (@mkasztelnik)
- Service categories (@mkasztelnik)
- Service order possibility (@mkasztelnik)
- Configure `database_cleaner` for rspec (@mkasztelnik)
- Service terms of use with markdown renderer (@mkasztelnik)
- Send email to order owner when order is created or updated (@mkasztelnik)
- User can ask about processed order (@mkasztelnik)
- Create first draft Ui layout (@kosmidma)
- Playground for designing views (@mkasztelnik)
- Bootstrap 4 style for will_paginate (@mkasztelnik)
- Possibility to configure development DB using ENV variables (@mkasztelnik)
- Possibility to configure elasticsearch URL using ENV variable (@wziajka)
- Bootstrap JS and font awesome regular (@michal-szostak)
- Service tagline (@martaswiatkowska)
- Transfer tabs from playground to services(@kosmidma)
- Add styling for services, improve global styles (@kosmidma)
- User affiliations (@mkasztelnik)
- Service and categories database seed (@bwilk)
- Conditional software version placeholder in frontend (@bwilk)
- Service owner can manage owned services (@mkasztelnik)
- Add rating for Service (@kmarszalek)
- Add JIRA integration (marketplace to jira) (@michal-szostak)
- Add open access services (#martaswiatkowska)
- Add HAML validation to overcommit via `haml-lint` (@michal-szostak)
- Add SCSS validation to overcommit via `scss-lint` (@michal-szostak)
- Jira webhook integration (@michal-szostak)
- Add footer at the bottom of the page (@kosmidma)
- Add styling for user's profile (@kosmidma)
- Add and styling static elements to sidebar (@kosmidma)
- Update service view (@kosmidma)
- Styling My Services view (@kosmidma)
- Styling Order Placement view (@kosmidma)
- Add dotenv gem (@michal-szostak)
- Change checkin service (@wziajka)
- Add filling database with services,
  categories and relations
  between them in seeds.rb (@goreck888)
- Styling Order Details view (@kosmidma)
- Create ticket in JIRA by open service order with adequate status "Done" (@goreck888)
- Added providers link (@martaswiatkowska)
- Styling Home view (@kosmidma)
- Corrections My Profile view (@kosmidma)
- Service opinion form and active job that send
  email to user about rating service
  5 days after order is ready (@kmarszalek)
- Sort services via selection of options in select box (@michal-szostak)
- Store Jira internal id in order change (@mkasztelnik)
- Create new order change when Jira comment is posted (@mkasztelnik)
- Show number of services in category (@mkasztelnik)
- Possibility to define checkin identifier and secret using env variables (@mkasztelnik)
- Add breadcrumbs to order index and show (@mkasztelnik)
- Tabs to My profile view (@kmarszalek)
- 3 steps ordering (@mkasztelnik)
- New header & footer look (@kosmidma)
- Show 10, 20 or 30 services per page (@mkasztelnik)
- Go to order configuration step directly when there is only one offer (@mkasztelnik)
- Autoselect default project to open access
  service order and go directly to summary page (@mkasztelnik)
- Cannot order service when there is not offers (@mkasztelnik)
- Related services (@mkasztelnik)
- Service activate message (@mkasztelnik)
- Order steps layout (@mkasztelnik)
- Sidekiq for delayed jobs (@mkasztelnik)
- Admin administration panel stub with sidekiq monitoring and MP version (@mkasztelnik)
- Render root categories in page footer (@mkasztelnik)
- Use bootstrap cards to show service offers (@mkasztelnik)
- Add service logo (@mkasztelnik)
- Select affiliation on service order configuration page (@mkasztelnik)
- Styling of the 3rd step of the ordering process (@jswk)
- Add main navbar content and style it as in EOSC Portal (@jswk)
- Add real providers and missing entries in services in data.yml(@goreck888)
- Add known services relations in db/data.yml(@goreck888)
- Add filtering option to services (@michal-szostak)
- Optional additional information on configuration step (@martaswiatkowska)
- Research areas to service (@martaswiatkowska)
- Extend filtering for "dedicated for" field (@michal-szostak)
- Add sidekiq yaml configuration file (@wziajka)
- Add smtp configuration (@wziajka)
- Create new project on order configuration page (@mkasztelnik)
- Show alert for logged in user when there is not active affiliation (@mkasztelnik)
- Style ordered service view and remove mocked data (@mkasztelnik)
- Add logos to the services (@goreck888)
- User need to accept terms and conditions to order service (@mkasztelnik)
- Add new relic rpm (@mkasztelnik)
- Category hierarchical services count (@mkasztelnik)
- Show validation error when project is not selected for ordered service (@mkasztelnik)
- filter by status on my serices view (@martaswiatkowska)
- Simple form checks validation if conditions (@mkasztelnik)
- Clickable next order nav step (@mkasztelnik)
- Affiliation last step - consent (@martaswiatkowska)
- Multicheckbox widget to filters (providers & dedicated for) (@michal-szostak)
- Category tree in sidebar (@michal-szostak)
- Global filters to category view (@michal-szostak)
- Add offers to the services (@goreck888)
- Google analytics integration (@mkasztelnik)
- Friendly urls for categories and services (@mkasztelnik)
- Category select box to text searchbar (@michal-szostak)
- Fill order fields using predefined project fields (@mkasztelnik, @martaswiatkowska)
- Show offers sections only when there is more than 1 offer (@mkasztelnik)
- Dedicated ordering process for open access services (@mkasztelnik)
- Email signature and layout (@mkasztelnik, @abacz)
- Related Infrastructures and Platforms to filter section of services list (@martaswiatkowska)
- Related Infrastructures and Platforms to service details view (@kmarszalek)
- Technical parameters display in service offers (@michal-szostak)
- Add "All Services" link with services count
  above categories navigation in sidebar (@michal-szostak)
- Show "Go to the service" for catalog service (@mkasztelnik)
- Show affiliation info for project item (@jswk)
- Add a landing page for when affiliation is activated (@jswk)
- Favicon (@michal-szostak)
- Research area hierarchy (@mkasztelnik)
- Redirect user from `/affiliations` to `/profile` (@mkasztelnik)
- Service tags (@mkasztelnik)
- Customizable from email (@mkasztelnik)
- Flash fade out after 5 seconds (@mkasztelnik)
- Add new supported JIRA states (rejected, waiting for response) (@michal-szostak)
- ASSET_HOST and ASSET_PROTOCOL for mailer config (@kmarszalek)
- Additional field mapping to JIRA order (@michal-szostak)
- Possibility to setup RATE_AFTER_PERIOD ENV variable (@kmarszalek)
- Category field on create service view (@martaswiatkowska)
- Additional customer typologies fields for project_item and project (@martaswiatkowska)

### Changed

- Upgrade Sprockets gem to avoid CVE-2018-3760 vulnerability (@mkasztelnik)
- Fix and refactor seeds.rb to work properly (@goreck888)
- Update services and category list in data.yml (@goreck888)
- Update home view with static version (@kmarszalek)
- Upgrade service detail view (@kmarszalek)
- Rename `Order` to `ProjectItem` (@mkasztelnik)
- Rename `OrderChange` to `ProjectItemChange` (@mkasztelnik)
- Split backend for Service details view (@kmarszalek)
- Bootstrap improvements towards compliance with the guidelines (@jswk)
- Improve styling of affiliation list in profile and project list (@jswk)
- Deny to destroy an affiliation which is associated with a project item (@jswk)
- Styling of filters (@michal-szostak)
- Styling
  of ordering steps (@jarekzet, @michal-szostak)
- Remove description under "Services" header
  in services, add category description
  in categories (@michal-szostak)
- Reorder form parts in order/configuration (@michal-szostak)
- On project item view show order history in reversed order (@martaswiatkowska)
- Hide service offers on service about page if no offers are available (@michal-szostak)
- Rename "Some Header" in services' about page to "Documents" (@michal-szostak)
- Hide TODO Technical Parameters from service offer selection (@michal-szostak)
- Fields on Service entry to not be required (@kmarszalek)
- Link to webpage on project_item view (#martaswiatkowska)
- Url of terms and condition hint are taken from service.term_of_use_url (@martaswiatkowska)
- Platforms are not mandatory (@martaswiatkowska)
- Base URL for footer link updated to `https://eosc-portal.eu` (@mkasztelnik)
- Changed VO to Research groups in filters UI (@michal-szostak)
- Unify confirmation views - order, new affiliation, affiliation confirmations (@mkasztelnik)
- Improve wording of service, affiliation and project item mails (@jswk)
- Replace dedicated_for with target_group (@martaswiatkowska)
- Rating to three field form service_rating, order_rating and opinion (@kmarszalek)

### Deprecated

### Removed

- Remove default devise session routes, only logout remain (@mkasztelnik)

### Fixed

- Correctly expand affiliation accordions in profile (@jswk)
- Insert a line-break after button(s) in service header right panel (@jswk)
- Search by text from any view (@michal-szostak)
- Search does not preserve `page`
  query param (@michal-szostak)
- Multicheckbox does not take into account
  selected category when calculating
  available services (@michal-szostak)
- Change default sort order for services to name ascending (@michal-szostak)
- Open access services transition to "Done" state (@michal-szostak)
- Affiliations UI on small screens (@jarekzet)
- Support for Select type custom fields in JIRA (`CP-CustomerTypology`) (@michal-szostak)
- Input for tag_list for Service form in backoffice (@kmarszalek)

### Security
