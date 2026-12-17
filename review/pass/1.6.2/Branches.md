# Remote cleanup after 1.6.1

The remote went from 86 branches to two. All 14 tag targets were already in the history of main, including the commits behind five annotated tags. All nine releases and their 15 assets survived unchanged. The delivery branch contained a completed one-off upload workflow. No release, active workflow or download URL depended on it. The deletion used a single atomic push with each old tip pinned.

## Mac downloads verified after cleanup

- [Dustline-1.6.1-macOS.zip](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.6.1/Dustline-1.6.1-macOS.zip) `sha256:e35cd46bb789399ca758c07251dd836b029b306e7070ade6805d99cf29aae31b`
- [Dustline-1.6.0-macOS.zip](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.6.0/Dustline-1.6.0-macOS.zip) `sha256:8bc0b8fdbac92f8e9b70c51705152f8cf011caff97ba5a6a56dbba67d95af1d9`

## Retained at cleanup

| Ref | Tip |
|---|---|
| `heads/archive/pre-fleet-a8c5ad2` | `a8c5ad2637619715c86a2e984e693c99ba1aa161` |
| `heads/main` | `c20987b55c5ec443737bb11cd2e4264ec2854adf` |
| `tags/v1.0-rc1` | `292d69935f4baf274244150c280e9828c7bfd4a1` |
| `tags/v1.1-rc1` | `a73ad7343aec87c8b829e3c89760224f0cb4b1ee` |
| `tags/v1.2-rc1` | `7cf58e1ee9a0c2b51c084284717fad2745d2d181` |
| `tags/v1.2.1-rc1` | `276640611fb10b60b3394fde8df7e69e51ddc416` |
| `tags/v1.3-rc1` | `853660f71787c572c70476b56b45777847ac5511` |
| `tags/v1.4.5` | `30fadb0b272137b5882bbb2a0b48781732b80edd` |
| `tags/v1.4.6` | `2850b9fe9963ebf5eeb5fe6ee468da6b9c043835` |
| `tags/v1.4.7` | `058987037e66c06fa28815ebbb98d13f1ec83821` |
| `tags/v1.4.8` | `67aa3f42b8e0f6189242fad703b3ea7515208607` |
| `tags/v1.4.9` | `b30c79c9e69b5b25b5c6b8687d90e76df8e47d39` |
| `tags/v1.5.0` | `505def9cce5c6cab1fd2d8f4dd6f0c3e91cef456` |
| `tags/v1.5.1` | `093ee42d05c39691a7e9f2bfc567caa130d5aef4` |
| `tags/v1.6.0` | `f56e83cd9f8be47d8dbe1d5c226cc5245793a355` |
| `tags/v1.6.1` | `c20987b55c5ec443737bb11cd2e4264ec2854adf` |

## Deleted temporary heads

| Ref | Tip |
|---|---|
| `heads/check-dustline-151` | `b7f575e7347f3b69cb553b3835816331c82fb826` |
| `heads/check-dustline-160` | `feab124fd3c05d740975c2a7a9a10b65a8111a3a` |
| `heads/check-dustline-film151` | `5aaeb11452ed635ff1576952240f8d26bed7f23d` |
| `heads/delivery-dustline-161` | `8253a78dac1d43042ddc8f766436d79030ae7435` |
| `heads/film-clock-151` | `c0c5d2b1e8883a0d975402c64fa42581fd8a5cb2` |
| `heads/film-dustline-151-auger` | `5a75bf011ce36edd52a62807e789245f80f4eff8` |
| `heads/film-dustline-151-auger2` | `dbfa538000601afaeca840f21b6d3ea2fe18d91c` |
| `heads/film-dustline-151-blockade` | `6923a503b1f640d90d67e2290b47101d3e4d3960` |
| `heads/film-dustline-151-charge` | `25a32c48089dec8a5429cadf1573db7ee2016d7c` |
| `heads/film-dustline-151-spill` | `bdbaec7af252aa4f9b376f8190acf9e0bbc63b18` |
| `heads/film-dustline-151hd-auger-back` | `083619f725dca9b0bbbef6a2f05f01b21a794206` |
| `heads/film-dustline-151hd-auger-front` | `a2d67f56754a412f13abff07b1bc54c4efe1778c` |
| `heads/film-dustline-151hd-blockade-back` | `30ad90ef276d729dbe1937df84e84032a0bff40a` |
| `heads/film-dustline-151hd-blockade-front` | `a41c2556459cce7ad4a739ae2666a9b779dd7f97` |
| `heads/film-dustline-151hd-charge-back` | `db5cf85bdb92906c36d1068a2094ca28edf97d60` |
| `heads/film-dustline-151hd-charge-front` | `2f67c7afa3527bd92fc02a1e974eb7edc61cec60` |
| `heads/film-dustline-151hd-spill-back` | `7dd5fbca5b48951e20ead124eecbc1b82c91880a` |
| `heads/film-dustline-151hd-spill-front` | `245493b2da90cc2cb60535ba883648eaa59c4b6e` |
| `heads/film-dustline-151x-auger-back` | `01ec19273c5065c4e9ee9cfca751dd51fd220f2f` |
| `heads/film-dustline-151x-auger-front` | `3cc272018fb1d8285ffc8f3bcac077695c00b98b` |
| `heads/film-dustline-151x-blockade-back` | `3b7a33ff2ca17e2b31a9a75edd558c65f6c7cfd1` |
| `heads/film-dustline-151x-blockade-front` | `255b812578d99301b1311fef5da4554c54ea8d67` |
| `heads/film-dustline-151x-charge-back` | `549d4c5e56b1846b2f9630fcce20d8be5d27e799` |
| `heads/film-dustline-151x-charge-front` | `e4ede0a6deb2686238261108ce40bfcb93380835` |
| `heads/film-dustline-151x-spill-back` | `ca64679c033160a92e9250113fe7381120479e57` |
| `heads/film-dustline-151x-spill-front` | `9ce5497714e196e41f42ef2eec9f58261ccaadc0` |
| `heads/records-dustline-160-50031795022-canal` | `4a3708aa8b83e0a6804b5ff6572120eecf8af1f1` |
| `heads/records-dustline-160-50031795022-coast` | `b90f87da60b4e5387e2887958e30cc2429314d34` |
| `heads/records-dustline-160-50031795022-deadwater` | `a25b0285035a9b9e93c731f89b31b2d92bbce029` |
| `heads/records-dustline-160-50031795022-dock` | `465f249ac284f75f0cda84de419f9d30d1ae034c` |
| `heads/records-dustline-160-50031795022-limekiln` | `6ec66b96f4d4b62040c6b28e953a21de61434b1f` |
| `heads/records-dustline-160-50031795022-mill` | `6c448cdfa3f6680c6277f5ecdefee53791b8e2d3` |
| `heads/records-dustline-160-50031795022-salt` | `3e188c88b851f0cb5fcdc9af78cfd758e358af31` |
| `heads/records-dustline-160-50031795022-thaw` | `9008d85b462fdf567219a963c3b739544139c287` |
| `heads/records-dustline-160-50031917926-canal` | `50c55c7a4f4741cbd452ffa5e762ce32457aec7c` |
| `heads/records-dustline-160-50031917926-coast` | `ac65def7d1479f5254b8269df022bd90ced9e75b` |
| `heads/records-dustline-160-50031917926-deadwater` | `cfa0f06872281e557588109c4232749489f6b804` |
| `heads/records-dustline-160-50031917926-dock` | `29e9f40bc70653e2db6869dada75d5f8aae9c703` |
| `heads/records-dustline-160-50031917926-limekiln` | `e48d25f5b51dbb55ae2388b650bf3833189d1aed` |
| `heads/records-dustline-160-50031917926-mill` | `6f336b5e80d2cc49277f2c69f21f4beb4e21738c` |
| `heads/records-dustline-160-50031917926-salt` | `d51b0eff951fb58bc38869bfe7fe8b5d29bb6be0` |
| `heads/records-dustline-160-50031917926-thaw` | `388657c8f1d0e4beb3165c5cfb8aaee177c92b8d` |
| `heads/records-dustline-160-50032153553-canal` | `f3dd7be9423a047cbb9e7d95455238dc49cb5afb` |
| `heads/records-dustline-160-50032153553-coast` | `f66aa1bcfdfe06043ecef564d8d62601946bab51` |
| `heads/records-dustline-160-50032153553-deadwater` | `7758d3550dfbd1a80d3c87eb0aa25b543ce590bc` |
| `heads/records-dustline-160-50032153553-dock` | `c411b27b9fda5a6b3fe3b1f83ea0cbfecb707bbe` |
| `heads/records-dustline-160-50032153553-limekiln` | `b817a19237dae942e810182dbd6d0fe017653f41` |
| `heads/records-dustline-160-50032153553-mill` | `975ff4447f3dfe6b7b4f0cf011b49efb91d4f06e` |
| `heads/records-dustline-160-50032153553-salt` | `cb8ead812239252c0ff9b88193308160af6b8ca4` |
| `heads/records-dustline-160-50032153553-thaw` | `42e09726bfa26f147757d3e6af7e1b00ac5bcc16` |
| `heads/records-dustline-160-50032477185-canal` | `ae39a1bfa37c09a0b585e10e230c55ea3f54a273` |
| `heads/records-dustline-160-50032477185-coast` | `682992686b7c5d433be686d2e3c907f8aa33e9fc` |
| `heads/records-dustline-160-50032477185-deadwater` | `bf470896fdb3ab2618be88c2102e146a0f5fd6b6` |
| `heads/records-dustline-160-50032477185-dock` | `0ce58f95ee53b25801d396cc640e1fd63ce38d0e` |
| `heads/records-dustline-160-50032477185-limekiln` | `b1a7bc76b33daab84b152ed6a8c80db78f27617e` |
| `heads/records-dustline-160-50032477185-mill` | `1a4d7b74f9418c187a2f3b59673d48e058ef2aa4` |
| `heads/records-dustline-160-50032477185-salt` | `301486608392a69d042ef83f8c2f486b29974db1` |
| `heads/records-dustline-160-50032477185-thaw` | `dfd1e6171aec7ad4616751faa6813839339a694c` |
| `heads/records-dustline-160-50032777054-1` | `b7c9204e1e92d349a7f704c6e92bff2688297901` |
| `heads/records-dustline-160-50032777054-2` | `a1abf9c023b3006c3c391299c8823a666c5fb4c0` |
| `heads/records-dustline-160-50032777054-3` | `9f3f8771cb21742bd645fa2233aecdd67034fc98` |
| `heads/records-dustline-160-50032777054-4` | `ec297f68da5b52cb5ed2208f2f17671a9a5af95c` |
| `heads/records-dustline-160-50032777054-5` | `4ce892836fbd6bd494a367db07800fd62a3bfad0` |
| `heads/records-dustline-160-50032777054-6` | `a2ac8653574e0560fde9cdb4cbbe4bff6cd6ad05` |
| `heads/records-dustline-160-50033162298-canal` | `85627ac21b7578a15555c33ed8596431a54686e4` |
| `heads/records-dustline-160-50033162298-coast` | `590548e3d7080bedc0b1232b9cf3dca24db27c3e` |
| `heads/records-dustline-160-50033162298-deadwater` | `360bab6a856a338542d6f3a7094cbfaa9fa0181f` |
| `heads/records-dustline-160-50033162298-dock` | `2fcbc8c4403f4a61d942b110c9a435f68f982dcc` |
| `heads/records-dustline-160-50033162298-limekiln` | `6bb7972a357f133c6f3bcbd3f8e663c64822b660` |
| `heads/records-dustline-160-50033162298-mill` | `8e8df3704d40bb5748bdd78d74e941d0d22c8512` |
| `heads/records-dustline-160-50033162298-salt` | `392e24a520f5edcc1814853f65cc347cc657c151` |
| `heads/records-dustline-160-50033162298-thaw` | `b7511d5363e822bf00cb7d8462703a81296ddc6c` |
| `heads/records-dustline-160-50033621926-canal` | `fdfc1db6499736efce7dcfd1edebace497d1a8a9` |
| `heads/records-dustline-160-50033621926-coast` | `d887bb0fb0edf541dac43590a1773dfd56a3be51` |
| `heads/records-dustline-160-50033621926-deadwater` | `f61ddfa089c3c797a50a56a15abb91d6225d272d` |
| `heads/records-dustline-160-50033621926-dock` | `887cf6567d75788b7b3e6216cd3e89abe3e9d7d0` |
| `heads/records-dustline-160-50033621926-limekiln` | `dbab5141b8d677d600470947d00847a31df4dddd` |
| `heads/records-dustline-160-50033621926-mill` | `8151f59b9bd4f19aa714e14a47b890950e635437` |
| `heads/records-dustline-160-50033621926-salt` | `a20794dc2af0ff850c7128278f0f9f3485e822e9` |
| `heads/records-dustline-160-50033621926-thaw` | `17b56e5cb50d385fd1e6d116591a9fcfa2e59d89` |
| `heads/stage-dustline-macos-146` | `edf9c6901e947d55fa1ec1bd22d7e8cc06a85486` |
| `heads/stage-dustline-macos-151` | `71c6a7e9fc5ee681312ece9ea78e730c068384a7` |
| `heads/stage-dustline-macos-160` | `da1832af9ba152354df975859ad302d83243ccb2` |
| `heads/stage-dustline-movies-151` | `29cca24f0bf50d813f47b5b8e599809aae003204` |
