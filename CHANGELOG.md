# 更新日志

按版本倒序记录已发布二进制的变更与校验值。本扩展只分发 ZTS 一档，每条末尾的「运行时」行标明该版二进制对应的 PHP 小版本 / API / 线程档位。

## v1.6.9 — 2026-12-31

- feat: 站点全局 config/router.php 从「不读」变为可读——Data::load 是白名单式的，只认 param/container/composer/loader/event/midware 六个文件名，router.php 落在全局 config 目录里会被静默跳过，所以站点从来没有地方声明自己的入口；入口只能由模块（app/ 各模块或 vendor 包）声明，而它们的条目都要过 Route::process 加「模块@」键前缀与 handler 补模块名，站点级那份没有模块名可补。补一支 router.php 之后，「这一段不属于任何模块」就由键名里没有 @ 唯一标识（模块条目必然带 @），Compile 那侧靠这个判别来源，不需要新增配置段、不需要 priority、也不需要新的配置文件。约束写进注释：这一段不过 Route::process，handler 必须写全名 模块\控制器@动作，路由名里不要含 @。对现有站点零影响——没这个文件时分支不进；有文件时 1.6.8 也从不读它（实测 Data::load 对一个只放了 router.php 的目录返回空数组），所以这条改动不会改动任何既有站点的产物。
- feat: 站点级路由条目占住编译表的头尾，入口由站点自己定（版本号 1.6.9）——路由的两套次序方向相反：静态表是同 rule 后写的赢，动态分支是先命中的赢（分块正则按注册次序拼，MARK 序号跟 handler 下标同步）。所以入口写在全局 config/router.php 里只挪一个位置必然输掉另一头，站点条目排在最前能赢动态、却把静态让给后注册的模块。改法是两头分开占：键名里没有 @ 的条目视为站点级，先用 array_merge(site, routers) 把它们挪到遍历序最前（动态分支因此排最前），静态那一份不在主循环里落表，改成收进 site_static/site_owner，等所有模块处理完再补写并记一行覆盖日志。没有站点条目时完全不碰 routers，遍历序与原本一致。同一条 rule 被两个来源登记原先是静默覆盖，现在写进 error_log（不调 Logger：本方法跑在配置缓存的构造里，取容器服务会递归构造自己）；日志只多一行，缓存内容不变。用 array_merge 出新产品而不是就地改序，传进来的 routers 与调用方共享引用（实测调用侧数组在新产物下仍未被改动）。验证是宿主 1.6.8 与本轮构建的 1.6.9 两份 dll 同一探针同一份空 ini 只换扩展：无站点条目时 static/dynamic/handler 三段 md5 逐字节相同（9948d952/3360c2ef/477cd309，且都等于线上 home 站的 system_config.php）；注入一条 entry 后 _get_/ 从 home\index@index 变为站点写的 handler 并多一行覆盖日志；把站点条目排到表尾时动态分支仍在最前（不依赖上游合并次序）；数字键与带 host 的条目行为符合既有边界（host 版只占自己的键，不顶掉模块的无 host 同 rule）。

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `cc676c074e52fc9f94056cc7b00bd2525a7353b43e3b984a77c5050567153e1e` |
| xqkeji.so | `cbd420e6a4fa384c530bd37093a8acd3dcf237d415758a37a6eec28f37dd5136` |

运行时：PHP 8.6 / API 20261112 / ZTS

## v1.6.8 — 2026-12-29

- fix: 模型构造回填 className，按类名注册的模型事件从恒不派发变为可派发（版本号 1.6.8）—— mongodb/Model.zep:240-247 只在构造参数非空时把 className 写进属性，而应用模型的唯一来路 mvc/builder/Model.zep:88 是无参 new（create_instance），所以属性恒是 185 行声明的空串；Event::trigger 取键用 method_exists(getClassName) ? getClassName() : get_class（Event.zep:133-142），空串小写后在 events 表里必然落空，接着静默走 method_exists 与模型 event 属性两条回退，都不命中就当没有事件——config/event.php 里按模型类名注册的那类写法在 1.6.7 及以前全部无效，且不报错。表单侧同一件事由 AbstractForm.zep:123-132 的 get_class 兜底，所以表单与元素的注册一直好用，坏的只有模型这一半。真机证据：crm 库 admin_dept 技术部那条 leader 存成了 JSON 字符串，说明它的 beforeWrite 归一化从没跑过，按 leader.uid 反查部门因此恒空。修法是在 else 分支把已经是 get_class(this) 的局部变量回填给属性，四行注释写明这行为什么不能省。不动 setAttr 的「同字段只写一次」闸门（Model.zep:1313）——那是表单绑定与显式赋值的优先级语义，改动影响面比这条 bug 大；消费者要绕过闸门写归一化值走 data()（Model.zep:1194），xq-app-admin 的部门负责人事件已按这条路改。验证是同一探针同一份 ini 只换 DLL：1.6.7 侧 getClassName 是空串、leader 保持字符串，1.6.8 侧 getClassName 拿到全类名、beforeWrite 与 beforeInsert 都进、leader 落成 MongoDB 原生数组，并由 getChangedData 带进差分入库。

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `34dda429ca0dc49ecbe78da53771e18d96c9bf359bb09736e68675af6bc643c1` |
| xqkeji.so | `87d1b29d096746d16d85f5a2591aab51e04cf94196698d1539050286be44b761` |

运行时：PHP 8.6 / API 20261112 / ZTS

## v1.6.7 — 2026-12-29

- fix: 缺失语言键回写的四处收口（版本号 1.6.7）—— LangConfig::buildMiss 原先把 composer 模块的缺失键写回 vendor/xqkeji/<包>/src/lang/<语言>.php，宿主用 path 仓库时那条路径是指向源码仓的联接，一次取词就能把 identity 行写进开发者自己的文件并被提交；装真目录的站点里 composer update/reinstall 又会无声把它冲掉。改成落 runtime/app/lang-missing/<模块>.<语言>.php 等人显式采纳（模块既不在 app 也不在 composerMap 里就跳过），两个坏处都没有。t() 取词多比一条 data != key：值恰好等于键本身的正是 buildMiss 当年回写的占位记录，它一旦遮蔽 base 段的真译文，提示就永久停在英文上、补多少译文都不生效，而键自映射本来就等价于返回键，跳过它不改变任何输出。记账条件再加 isset this->data["base"]：缓存翻新只认 getConfigFiles() 当时列出的文件，包文件的 mtime 是发布/打包日期、新装的包未必比缓存新，拿一份陈旧缓存去永久改源码不成立，只在 base 段在场时记账。file_put_contents 补 LOCK_EX（生成 C 里折叠成 ZVAL_LONG 2，与 PHP 常量实测同值）防常驻多 worker 交错写坏同一份文件。

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `2e19553607743ade0915a727af3ccbf3109e3c7edf66faca8da03f9003abe99b` |
| xqkeji.so | `00bf447cfd9e60f6085d1e7c03afc2be3a68d23dfa6d39b1ee06500a550cc420` |

运行时：PHP 8.6 / API 20261112 / ZTS

## v1.6.6 — 2026-12-28

- feat: 配置缓存补数据侧失效指纹（版本号 1.6.6）—— AbstractConfigCache 的构造在 XQ_CACHE_TTL 之后多比一次「数据指纹」：子类可实现 getDbStamp() 返回一个底层数据一变就一定变的短串，基类把它连同缓存文件落到 <缓存文件>.php.stamp，每次构造比一次、不等就重建。AdminConfig 取 Mongo config 集合的「行数 + 最大 update_time」，TreeConfig 对节点表同理（它原先连写侧事件都没有，getConfigFiles() 恒空，节点改完只能人工点后台「更新缓存文件」）。不给批量写补 afterUpdate/afterDelete 事件，是因为 mongodb/Model.zep:725 在任何 update 路径（含 save(data,where)）都会自动抬 update_time、删除改的是行数，两样都已在指纹里；仍盖不住的只剩绕过框架直接改库又不动 update_time 的那类（手工 update、恢复备份），那由上一版的 XQ_CACHE_TTL 封顶。指纹在读数据之前取——事后取的话，读完与落盘之间插进来的一次改库会被标成「已含」，之后每次比对都相等、那条改动永久读不到，先取只会多重建一次；缓存写成才落 .stamp，写失败不记，避免「指纹说新、缓存还是旧的」自我封口。XQ_CACHE_STAMP=false 关掉这步即退回 1.6.5 行为（代价是每次构造多两次库查询，库在另一台机器上时要算这笔账）；库不通时 getDbStamp() 返回 null 当作没变化，缓存文件存在的意义正是顶住请求，不该因判不了指纹把整站变 500。两处实现都用 create_instance/Model::getModel 各取一个新实例：order()/count()/value() 由 mongodb/Model.zep:1094 的 __call 转发，Zephir 编译期按声明类查方法，new Config()->order(...) 直接报 does not implement method；而 Model::db() 复用 queryInstance，同一实例先 order 再 count 会把排序带进 count
- docs: 补记数据侧指纹的秒级粒度（不改扩展行为，只动 README 与 getDbStamp 的说明）—— 实测同一秒内绕开写侧事件连改两回库，指纹的两个输入（行数、最大 update_time）都不会再动，.stamp 停在第一次的值、缓存不跟进；隔 1.2 秒再写，下一轮就读到。要压到零得把 update_time 改成毫秒，那会动到写库的数据格式，本版不做，静默期由 XQ_CACHE_TTL 封顶。同时把线上正/反向实测的数字写进 README：改回 admin_email 的 update_time 后下一个请求重建（mtime 09:37:44→09:39:33、stamp 4-1798421343→4-1798369551），随后五个请求 mtime 与 stamp 都不动；同一脚本 NOSTAMP 对照始终读不到新值

| 文件 | SHA-256 |
| --- | --- |
| php_xqkeji.dll | `b857891c5b8fa7ba581ba995cafdef41761f421ab87c622ecd4e31196cf7bee4` |
| xqkeji.so | `4b70087bf419ee306823393b148e8917d1fd703fe42d6d947e76ffb8a0600b5d` |

运行时：PHP 8.6 / API 20261112 / ZTS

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
