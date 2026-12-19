# 更新日志

按版本倒序记录已发布二进制（PHP 8.5 / API 20250925 / NTS）的变更与校验值。

## v1.4.0 — 2026-12-19

- chore: 发版脚本推送改默认开，--no-push/XQ_PUSH=0 才停本地（不占版本号）
- feat: 数据权限改造，scope.php 目录与 acl 同构三层，运行时按 方法=>控制器=>模块 阶梯取档，新增 Scope 授权元素与内置四范围类，版本号 1.4.0

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `1bb8a3f411e4f8c2a675ba094cc277040837c73b43c63137e4b3afe45d1d031a` |
| xqkeji.so | `970a2887b77d0febf526a65d85c93069b4dacc2a2f27a9d065ad475faa96cc8b` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.27 — 2026-12-19

- chore: 发版闸门补装载实测与 sha 复核，推送改 --push/XQ_PUSH=1 显式开闸（不占版本号）
- feat: where 支持条件组写法，一组 OR 条件编译成嵌套 $or 不再并进顶层桶，版本号 1.3.27

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `e53f778ede00e6681d0a3c701eb612976b558a3790650b943504a66504ef7290` |
| xqkeji.so | `290928be859b4ba918c59cf4575a0d27121e06aff9c329d98e8c8ca0ff0d5b8e` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.26 — 2026-12-18

- chore: 清单生成器 tools/agentdoc.php 落仓，AGENTS.md 写清三条边界与雷区（不占版本号）
- feat: 出图与校验动作对齐 admin_config.captcha_type，关码时不再出图也不再写会话键，版本号 1.3.26

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `e17e7b9911b544f9073dd5d472457859518ae6202aaea431d7ed97462b52f637` |
| xqkeji.so | `39d633c6a998039310334175ebd95642e47a85ce02be7b2575dbba3d51ed937f` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.25 — 2026-12-17

- feat: 图形验证码入口统一到弹窗并把改名收口，邮箱码改由 captcha_type 单点闸门，版本号 1.3.25

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `ad828201b63ff1ae44be1489f91b3697569ceee8b2e05b147de046614150e6e6` |
| xqkeji.so | `b5c25dd35129f1d54bb0fda0055f9536cdc87e8e32c7eed3c1e1231678e7f837` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.24 — 2026-12-15

- feat: Rows 元素渲染时注册 xq-rows 脚本并在 DOMContentLoaded 初始化，版本号 1.3.24

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `c0d5aba565bf162c682c935fe7d47ef2f0641979b5198fd70b138e31a323464c` |
| xqkeji.so | `a52d873b6b2707141ef20e3c7d994172493d40e74ba1f74a7d0ccd346fc443d9` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.23 — 2026-12-14

- feat: 署名头改为 Powered-By-XqKeji 并在扩展层强制，版本号 1.3.23

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `f793d406f267db8640f22c8023a70a75dbfff515bc2541688e0b897d136d9358` |
| xqkeji.so | `a40afd023153b83e3b9fb09081050e89cb796f52effcfad555e83d05c0eb8337` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.22 — 2026-12-13

- feat: form/element 新增 Rows 多行选择控件基类，版本号 1.3.22

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `6c2627a70d11ea627726b223e322b88707ec67e43421d1ff5c09255cb48c1a81` |
| xqkeji.so | `8cd94c1826fb9f9e3d60a82bd507da0acbb75497b57aefbae1977575c54e8584` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.21 — 2026-12-10

- fix: 请求方 page-size=0 不再摘掉分页上限，版本号 1.3.21

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `3ba60d9336766386c70ae2c795ae2171775a601036ec329b4c10021ba44077c6` |
| xqkeji.so | `ea34f2e7befc9d100cfa66620161f8e9bca2e738f6083918f34d6e941e7622ec` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.20 — 2026-12-10

- fix: 具名取参补齐操作符顶层键中和，分页与 projection 收口，版本号 1.3.20

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `cd9adfa66cd4b4bad878c596f8eeaf65d8bfa354409f1ed7a7e797b7a095a053` |
| xqkeji.so | `7d6830c5a74620ef9702c5dd4acbe1d360704b11500681b4c072c8c6de5c65f8` |

运行时：PHP 8.5 / API 20250925 / NTS

## v1.3.19 — 2026-12-10

- fix: Cookie 的 Secure/HttpOnly/SameSite 收敛到 cookies 服务定义单一出处
- fix: MongoDB 操作符注入面收口，版本号 1.3.19

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `08df4ef0e7bbda10f85e6fceb913ba3494295b62e28502eef54d36bc63d28e0f` |
| xqkeji.so | `070f8c17d6a957c4fe41ad2337cc2ff7e551b2d2b1ead7409e7c7d9bf56b9a24` |

运行时：PHP 8.5 / API 20250925 / NTS
