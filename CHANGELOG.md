# 更新日志

按版本倒序记录已发布二进制的变更与校验值。本扩展只分发 ZTS 一档，每条末尾的「运行时」行标明该版二进制对应的 PHP 小版本 / API / 线程档位。

## v1.6.3 — 2026-12-24

- feat: 会话适配器补 PHP 8.6 要求的 create_sid/validateId（AbstractAdapter 出 32 位十六进制号、validateId 与 PHP 缺省同语义不改行为，Redis/Stream 继承）、署名头值改由 Headers::signatureValue() 派生版本号（C 侧 XQ_SIGNATURE_LINE 取生成头 PHP_XQKEJI_VERSION，fpm 与 RR 两条路各自派生，发版 +1 不必再改这两处常量）、mongodb/Model 那段手写内联 C 的源码路径换成 10 位短码并把行号对齐本行，版本号 1.6.3

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `f47f23791e1ce2558ad2e0a4a89af0e82fce677c97bc0b741956f946a4cead38` |
| xqkeji.so | `a8ba6bbdf4f61a71151cfd59ad1696aeb4755968572bc7808c810a1c5b898781` |

运行时：PHP 8.6 / API 20261112 / ZTS
