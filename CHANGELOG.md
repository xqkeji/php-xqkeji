# 更新日志

按版本倒序记录已发布二进制的变更与校验值。本扩展只分发 ZTS 一档，每条末尾的「运行时」行标明该版二进制对应的 PHP 小版本 / API / 线程档位。

## v1.6.5 — 2026-12-28

- feat: 配置缓存的两处失效补口（版本号 1.6.5）—— LangConfig 的监视表原先只列各包与各模块的 lang 文件，config/composer.php 自己不在里面，而包文件的 mtime 是发布/打包日期、可能比装机时写下的那份缓存旧，于是「新装了一个带语言的模块」这一类变更在 mtime 判定上永远看不见（SystemConfig 扫整个 config/ 早已盖住这头，lang 侧漏了）；AbstractConfigCache 的构造在 XQ_DEVELOP 门之外加一条 XQ_CACHE_TTL 判定，AdminConfig 的上游是 Mongo 的 config 集合、TreeConfig 的是节点表，两者 getConfigFiles() 返回空、mtime 判定对它们恒为假，生产模式下不经 save() 的批量写与直接改库/恢复备份就再没有路径能让缓存翻新，开关未定义时行为与旧版逐字一致，取常量而不是 param 是因为 param 自己就是一个缓存类、基类构造里读它会在 Container 登记 _instances 之前递归构造同一个服务

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `c417d9e139d2792fbcd5373597563bc8f6d0e97b9a2f6902bf742b8450ac0a00` |
| xqkeji.so | `df3e9ec96a446f2d431d0f1a08dab673310f2cea6317e12b503abf5c2fa6be0a` |

运行时：PHP 8.6 / API 20261112 / ZTS

## v1.6.4 — 2026-12-27

- fix: 消除 PHP 8.6 下的运行告警与表单空选项误判（版本号 1.6.4）—— Url::get 的空 uri 与 Menu 的空 url 都是合法入参，读 uri[0]/url[0] 前先判长度，否则 Uninitialized string offset 0 会随调用栈内联进页面；Router 那七处 str[0]=="[" 同补长度守卫；LangConfig 取词在路由未命中时把 null 模块名当空串（null 当下标在 8.4 起连 isset/empty 都报弃用）；AbstractConfigCache 的 is_double 改 is_float、mongodb/Model 的 is_integer 改 is_int（这两个别名自 8.6 起调用即 E_DEPRECATED）；Check/Radio 用 ===null 判「没配选项」，此前 ==null 对空数组为真会退化成单控件分支，绑定值是数组时把数组写进 value 属性导致渲染抛「不能被渲染」

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `a53d00a88ae53e400e36359782e8e1b9f6e6e0893b9eff1839af6e0bb80b606f` |
| xqkeji.so | `0ed638cb1df19a615abe8d05eb8c23b51a5fe2138c556e9f4796fe4671eece95` |

运行时：PHP 8.6 / API 20261112 / ZTS

## v1.6.3 — 2026-12-24

- feat: 会话适配器补 PHP 8.6 要求的 create_sid/validateId（AbstractAdapter 出 32 位十六进制号、validateId 与 PHP 缺省同语义不改行为，Redis/Stream 继承）、署名头值改由 Headers::signatureValue() 派生版本号（C 侧 XQ_SIGNATURE_LINE 取生成头 PHP_XQKEJI_VERSION，fpm 与 RR 两条路各自派生，发版 +1 不必再改这两处常量）、mongodb/Model 那段手写内联 C 的源码路径换成 10 位短码并把行号对齐本行，版本号 1.6.3

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `f47f23791e1ce2558ad2e0a4a89af0e82fce677c97bc0b741956f946a4cead38` |
| xqkeji.so | `a8ba6bbdf4f61a71151cfd59ad1696aeb4755968572bc7808c810a1c5b898781` |

运行时：PHP 8.6 / API 20261112 / ZTS
