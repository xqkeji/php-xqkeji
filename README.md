# php-xqkeji

xqkeji 低代码开发框架的 PHP C 扩展（二进制分发），包含 Windows（.dll）与 Linux（.so）平台的 PHP 扩展文件。

本仓库提供的是**框架运行所需的 PHP 扩展二进制包**；框架本体（低代码开发框架）为闭源软件。

> 许可：双重授权 —— 用户代码以任一 OSI 认证开源许可证公开发布即可免费使用本扩展，否则须事先取得商业授权；全文见 [LICENSE.md](./LICENSE.md)。

## 许可协议（双重授权）

本项目采用**双重授权**模式，您可任选其一：

1. **开源免费授权**：若您基于本扩展开发的应用程序（用户代码）以任一
   [OSI 认证的开源许可证](https://opensource.org/licenses)（如 GPL、LGPL、AGPL、MPL、MIT、BSD、Apache 等）公开发布，
   即可**免费使用**本扩展，无需购买商业授权。
2. **商业授权**：若您的用户代码**未**以 OSI 认证开源许可证开源（例如闭源商业软件、SaaS/云服务、嵌入式产品、内部工具等任意场景），
   则必须事先与授权方签署《商业许可协议》并支付费用后方可使用。

> 完整条款以仓库根目录的 [LICENSE.md](./LICENSE.md) 为准（中英双语）。

## 如何获取商业授权

- **什么场景需要**：用户代码未以任一 OSI 认证开源许可证公开发布，就需要事先签署《商业许可协议》并付费——闭源商业软件、SaaS/云服务、嵌入式产品、内部工具等场景也不例外（[LICENSE.md](./LICENSE.md) §3.2.1）。
- **洽询方式**：联系框架开发者（xqkeji），官网 https://xqkeji.cn/ 。
- **授权范围、使用期限、费用**：以双方另行签署的《商业许可协议》为准，该协议与本协议冲突时以《商业许可协议》优先（§3.2.2）。本仓库不含报价。
- **协议变更**：授权方可修改本协议，修改后经官网公告或其他方式通知；通知发布后 30 日内未提出异议视为接受，不同意应立即停止使用（§7.1）。

## 文件说明

- `php_xqkeji.dll`：Windows 平台 PHP 扩展
- `xqkeji.so`：Linux 平台 PHP 扩展
- `LICENSE.md`：双重授权协议全文（中英双语）
- `NOTICES`：第三方开源许可声明（Phalcon / BSD 3-Clause、Zephir / MIT），随二进制包一并发放，不得移除
- `LICENSE-roadrunner.md`：RoadRunner 二进制的 MIT 声明全文，只与 `rr` 镜像相关，不进扩展二进制包
- `Dockerfile`：Linux 运行镜像的构建文件，一个文件两个阶段：`fpm`（php-fpm）与 `rr`（RoadRunner），都含本扩展 + Composer/PIE 等工具链
- `.dockerignore`：裁剪构建上下文；`.git` 有 100 多 MB（每个版本一份二进制），不排除会显著拖慢构建

## 版本标签

标签只写扩展版本，形如 `v1.2.2`，**不要再带 `-php8.5` 这类后缀**。带后缀的写法会被 Composer/Packagist 判成 `Invalid version string`（实测 `v1.2.1-php8.5`、`1.0.8-php8.5` 全部拒绝，只有 `v1.2.1` 归一化成 `1.2.1.0`），Packagist 抓取时逐个 `Skipped tag ..., invalid tag name`，这就是本包在 Packagist 注册了却零版本的原因。同一个标签要同时喂给 GitHub Release、Packagist 和 Docker 镜像发布，所以统一按最严的规则命名。

目标 PHP 小版本不再进标签名，改为写在 `Dockerfile` 里的 `ARG PHP_BRANCH=8.6`；`release.yml`（拼 zip 文件名）和 `docker.yml`（选基础镜像）都从这里取。`main` 的平台层只跟 PHP 8.6 这一条线（8.5 已废弃，构建方式见下方「PHP 8.6 平台层实测」）。

发一个版本的顺序：

1. 提交新的 `xqkeji.so` 与 `php_xqkeji.dll`（两份都得是 ZTS 构建，`release.yml` 会先验档位再打包），并把 `Dockerfile` 的 `ARG PHP_BRANCH` 改成这份二进制对应的 PHP 小版本；
2. 打标签 `v1.2.2` 并推送，自动触发三件事：GitHub Release（两个 zip，文件名里仍带 `php8.6`）、Docker 镜像（`1.2.2-php8.6.1` / `php8.6` / `latest`）、Packagist 同步（前提是该仓库的 GitHub hook 还挂在 Packagist 上）；
3. 想立刻同步 Packagist，可在 [包编辑页](https://packagist.org/packages/xqkeji/xqkeji/edit) 点一次 **Update**，抓取日志会显示在这个页面下方。

## 用 PIE 安装

- **两侧都只支持 ZTS（线程安全）档的 PHP**：`composer.json` 里声明的是 `support-zts: true` / `support-nts: false`。Windows 要用下载页的 thread safe 构建，Linux 要用 `--enable-zts` 编出来的 PHP —— 官方 `php:8.6-fpm` / `php:8.6-cli` 即是。`php:8.5` 的官方镜像是 NTS（实测 `php:8.5-cli` 的扩展目录 `no-debug-non-zts-20250925`），Debian/Ubuntu 那类发行版打包的 php 也基本是 NTS（本仓未逐个实测，装前用 `php -i` 看 "PHP Extension Build" 那行是 `TS` 还是 `NTS`），这些都装不上。走 PIE 的用户会拿到明确报错（`This extension does not support being installed on a non-Thread Safe PHP installation`），手工拷 .so / .dll 的没有这道守卫。
- Linux：`pie install xqkeji/xqkeji`，命中本仓库 Release 里带 `-glibc-zts` 的资产（形如 `php_xqkeji-v1.6.3_php8.6-x86_64-linux-glibc-zts.zip`），包内根目录是 `xqkeji.so`。
- Windows：同样支持，但 PIE 在 Windows 只走预编译二进制，资产名形如 `php_xqkeji-v1.6.3-8.6-ts-vs18-x86_64.zip`（包内 DLL 与 zip 同名）；当前 .dll 只有 ZTS + VS18 + x64 一种构建，NTS 或其他编译器（VS17）的 PHP 装不上；VS18 这个编译器枚举 PIE 从 1.5 起才认得（实测 1.4.x 的 `WindowsCompiler` 只到 VS17），Windows 侧太老的 PIE 会先报取不到编译器，先 `pie -V` 升级。安装后 PIE 会落盘成 `ext/php_xqkeji.dll`，php.ini 里写 `extension=php_xqkeji.dll`。
- 两个名字里的版本都带标签的 `v`：PIE 用的是 Composer 报告的版本串，标签写 `v1.6.3` 时它不会帮你剥掉。`release.yml` 按这个规则打包，改名会让 `pie install` 找不到资产。
- 档位串在两侧不对称，别互相抄：Linux 是 `-zts`（`PrePackagedBinaryAssetName.php`），Windows 是 `-ts`（`ThreadSafetyMode::asShort()`）。ZTS 目标上 PIE 不再尝试「无后缀」的 Linux 资产名（带后缀与不带后缀两个模板都被填成 `-zts`），所以旧的 `-glibc.zip` / `-glibc-nts.zip` 在 ZTS 机器上一个都命不中；Windows 侧 `{ts}-{编译器}` 与 `{编译器}-{ts}` 两种顺序都会试。这两串连同 `vs18` 都写死在 `release.yml` 里，换 PHP 小版本时要按新 .dll 内嵌的那行 "PHP Extension Build" 一起改。

## Docker 镜像

`.github/workflows/docker.yml` 每次发布同时构建两个镜像，版本号规则完全相同，全部自动推导、不需要手写：

| 镜像 | SAPI | 启动命令 |
| --- | --- | --- |
| [`xqkeji/xqkeji`](https://hub.docker.com/r/xqkeji/xqkeji) | php-fpm | `php-fpm`（配外部 nginx / apache） |
| [`xqkeji/rr-xqkeji`](https://hub.docker.com/r/xqkeji/rr-xqkeji) | php-cli（与 fpm 同一次构建的 SAPI 档位）+ RoadRunner | `rr serve -c /var/www/html/.rr.yaml` |

| 触发 | 推送标签 | 用途 |
| --- | --- | --- |
| 打标签 `v1.2.2` | `1.2.2-php8.6.1`、`php8.6`、`latest` | 正式镜像。扩展版本取自标签名，PHP 小版本取自 `Dockerfile` 的 `ARG PHP_BRANCH`，末位补丁号由基础镜像实测得出 |
| `main` 分支提交 | `edge` | 验证 Dockerfile 与工具链改动，不会动 `latest` |

镜像内的 `xqkeji.so` 就是当前标签里的同一份文件，构建过程不下载任何外部扩展包；`LICENSE.md` 与 `NOTICES` 一并拷入镜像 `/usr/local/share/licenses/xqkeji/`，**不得移除**。

本地自行构建（不加 `--target` 时默认构建最后一个阶段 `rr`）：

``` shell
git checkout v1.6.3
docker build -t xqkeji/xqkeji:local --target fpm .
docker build -t xqkeji/rr-xqkeji:local --target rr .
```

### RoadRunner 镜像说明

`rr-xqkeji` 的阶段直接建立在 `xqkeji/xqkeji` 的同一份构建层之上，只在末尾多加一层 RoadRunner 二进制（版本钉在 `Dockerfile` 的 `ARG RR_VERSION`）。二进制取自官方镜像 `ghcr.io/roadrunner-server/roadrunner:${RR_VERSION}`（`COPY --from` 只取 `/usr/bin/rr`，官方镜像本身不进最终层），不走 GitHub Releases 的资产下载：与基础镜像同一条仓库通道，可按加速器配置走，架构也由 buildx 自动挑。官方镜像里没有 LICENSE 文件，MIT 声明取自仓库的 `LICENSE-roadrunner.md`，落盘到镜像 `/usr/local/share/licenses/roadrunner/LICENSE`。系统依赖、那两层装的 8 个扩展、Composer、PIE、`xqkeji.so` 与 php-fpm 镜像逐字节相同 —— 不需要为 RoadRunner 重编译扩展：RoadRunner 以独立进程调用镜像里的 CLI `php`，而官方镜像的 `-fpm` 与 `-cli` 出自同一次构建，线程安全档位一致（8.6 的 `-fpm` 与 `-cli` 都是 ZTS，见「PHP 8.6 平台层实测」第 1 条）。本扩展只发 ZTS 一份，rr 也就没有「换 NTS CLI」这条路了；顺带的收益是把 PHP 嵌进 Go 进程、只有 ZTS 构建可用的 FrankenPHP 从此也能用本扩展。

镜像内不预置 `.rr.yaml`：配置里的 `server.command` 要指向应用侧的 worker 桥接脚本，那属于宿主项目。**一个 rr 进程只服务一个站点**，所以 `.rr.yaml` 放在站点根、随项目走，容器也就一站一个（`dnmmp` 里命名 `rr-<站点>`）。这不是取舍而是 RR 3.3.2 的硬约束：`container/plugins.go` 只把 http 插件注册一次，插件 `Init()` 只读 `http` 这一个配置段，endure 容器没有具名实例机制，`http.<名字>:` 这种写法根本不会被解析（官方 63 KB 的配置样例里也没有任何带点的插件实例键）。宿主侧至少需要（键名按 RoadRunner 3.x 的配置样例）：

```yaml
version: '3'
http:
  # 样例里默认是 127.0.0.1，容器里必须改成 0.0.0.0 才能被外部访问
  address: 0.0.0.0:8080
  pool:
    # worker 常驻，PHP 的 RSHUTDOWN 不会每请求触发；靠定期重启兜住跨请求残留
    # 与内存增长。0 表示不限制（默认），生产建议给个非 0 值。
    max_jobs: 1024
  uploads:
    # multipart 分片的落点；框架 UploadedFile::storeFile 是复制不是 rename，
    # 源文件不会自动消失，放进项目 runtime/ 下才好随项目清理
    dir: /var/www/html/runtime/rr-uploads
server:
  # 容器内路径；-d display_errors=0 不能省 —— worker 是纯 cli 进程，一旦有字节写进
  # stdout（含 display_errors 打出的 warning），本轮 headers_sent() 永久为 true，
  # session_start 自己就失败
  command: "php -d display_errors=0 /var/www/html/psr-worker.php"
  # worker 进程拿到的环境变量来自这里（默认空 map），框架要读的键请显式列出
  env:
    APP_ENV: "production"
```

> worker 桥接脚本 `psr-worker.php` 由 `xqkeji/fast-admin` 骨架在项目根提供（`composer create-project` 即落盘），它把 RR 的请求还原成 `$_SERVER`/`$_ENV` 后调用 `App::handle()`，拿到的就是 PSR-7 响应——出口 `xqkeji\http\Response::toPsrResponse()` 自 1.3.10 起有，1.3.11 补齐了附件与响应头、把进程级静态纳入每轮复位，所以常驻模式请用到 **1.3.11 及以后**（Docker Hub 上现在只保留 `latest` / `php8.6` / `1.6.3-php8.6.1` / `edge` 四个标签，更早版本的镜像与 tag 已随仓库重开清掉）。
> `xqkeji/rr-xqkeji` 与 `xqkeji/xqkeji` 由同一份 docker 工作流在同一次 tag 触发里一起发布（两个阶段、同一版本号规则），所以 v1.3.10 及以后的 rr 镜像与 `latest` 里那份 `xqkeji.so` 都带这个出口；1.3.9 及更早的镜像没有，跑常驻会在响应出口处失败。核对任一镜像：
> `docker run --rm --entrypoint sh xqkeji/rr-xqkeji:latest -c 'strings "$(find /usr/local/lib/php/extensions -name xqkeji.so | head -1)" | grep -c toPsrResponse'` —— 非 0 即可用（1.6.3 的镜像实测输出 3；`latest`、`php8.6`、`1.6.3-php8.6.1` 是同一份构建，digest 相同）。
>
> 静态文件走 `http.static`（`dir` / `allow` / `forbid`）：RoadRunner 官方样例里写的是 `allow: [".txt", ".php"]`，照抄进生产等于把源码当静态资源发出去 —— 原来 nginx 那套「上传目录禁止执行 PHP」的守卫，在这里换成不要把 `.php` 放进 `allow`。`dnmmp` 的 rr 站点由 nginx 继续发静态、只把 `\.php` 反代给 rr，所以这条不适用。

> 自动发布依赖仓库 Secrets `DOCKERHUB_USERNAME` 与 `DOCKERHUB_TOKEN`（token 需有写权限；账号级 Read & Write 的 token 同时覆盖 `xqkeji/xqkeji` 与 `xqkeji/rr-xqkeji`）。
> 同一版本标签可能因上游工具（Composer、PIE）发新版而被重建覆盖；要锁死某一次构建，请引用镜像 digest（`xqkeji/xqkeji@sha256:...`）而不是标签。

## PHP 8.6 平台层实测

扩展与 PHP 小版本是硬绑定的：`ZEND_MODULE_API_NO` 逐个小版本递增（本机实测 `php-config --extension-dir`：8.5 是 `no-debug-non-zts-20250925`，8.6 是 `no-debug-zts-20261112`）。档位同样是硬约束，且本扩展现在只发 ZTS 一档：NTS 构建的 `xqkeji.so` 塞进 8.6 的镜像报 `undefined symbol: file_globals`（ZTS 侧导出的是 `file_globals_id`），ZTS 的那份装到 NTS 上同样装不上。工作树这两份的实测口径：`.so` 的未定义符号是 `file_globals_id` 与 `ts_resource_ex`，`.dll` 内嵌串是 `API20261112,TS,VS18`，即 PHP 8.6 / API20261112 / ZTS，`php:8.6-fpm` 容器里 `extension_loaded("xqkeji")` 为真。`Dockerfile` 的 fpm / rr 阶段以 `extension_loaded("xqkeji")` 断言收尾，正是把这种装法当场判失败的守卫；这里**不能**写成 `php -m | grep -iw xqkeji`：装载失败时 PHP 把 `Unable to load dynamic library 'xqkeji'` 这条 Warning 打到 stdout，里面正含扩展名，grep 匹配上就退 0，实测 `--target fpm` 会带着一个装不上的扩展构建成功。所以换小版本必须重编二进制。

`main` 上的 `Dockerfile` 已按 8.6 单条线落地：顶部就是 `ARG PHP_BRANCH=8.6`，装扩展只用 `docker-php-ext-*` 与 PIE，`install-php-extensions` 那一路整体删掉了（它依赖 8.6 已不存在的 pecl）。每层装完有断言兜着：逐个 `extension_loaded` 检查 `mbstring` / `redis` / `zip` / `gd` / `pdo_mysql` / `sockets` / `mongodb` / `zephir_parser`，`gd_info()` 里 JPEG/PNG/FreeType/WebP/AVIF 五项，以及 `php --ri mongodb` 含 `libmongoc SSL => enabled` —— 任一项缺失就让构建失败，不等运行期报 `undefined function`。平台层可单独验：`docker build --target base .` 造的就是不含 `xqkeji.so` 的平台层镜像；`--target fpm` / `rr` 要等仓库里放进 8.6 的 .so 才会过。

在 `php:8.6` 上实测到四条 8.6 特有的坎：

1. **官方 `php:8.6-fpm` 是 ZTS 构建**：`php -i` 的 configure 命令含 `--enable-zts`、`ZEND_THREAD_SAFE` 为 `true`（同法测 `php:8.5-cli` 为 `false`）。8.6 另有一档 `php:8.6-nts`（实测 `ZEND_THREAD_SAFE=false`、扩展目录 `no-debug-non-zts-20261112`），但它**不带 `php-fpm` 二进制**，是 CLI 专用档。因此 fpm 镜像在 8.6 上只能配 ZTS 扩展；`rr` 镜像的 worker 虽然是以独立进程调用 CLI `php`，理论上可以选档位，但本扩展只发 ZTS 一份，这条路实际上关掉了（`php:8.6-nts` 那档也装不上）。
2. **官方 8.6 镜像不再自带 mbstring**：8.5 的 configure 命令里有 `--enable-mbstring`，8.6 的没有，于是 `php -m` 里也就没有 mbstring。这一项不在本仓库 `Dockerfile` 的扩展列表里，所以配方 diff 上完全看不出来，只有逐模块比对才暴露 —— 补法是 apt 装 `libonig-dev` 再 `docker-php-ext-install mbstring`（实测装上后 oniguruma 版本与 8.5 同为 6.9.9）。
3. **8.6 镜像删掉了 `/usr/local/bin/{pecl,pear,peardev}`**（8.5 还有）。`install-php-extensions` 取 PECL 远程模块时会 `pecl: not found` 并以 127 退出。bundled 扩展（`mbstring` / `zip` / `gd` / `pdo_mysql` / `sockets`）改用 `docker-php-ext-install`，PECL 那几个（`redis` / `mongodb`）改用 PIE。
4. **Zend 头文件删掉了 `XtOffsetOf`**（8.5 在 `zend_portability.h:424`，8.6 全树零命中），凡用它编扩展都会报 `error: expected expression before ...`。框架源码仓自己的 Zephir 内核在用它：`ext/kernel/generator.h:77`、`ext/kernel/generator.c`，以及生成码 `build/xqkeji/xqkeji.zep.c`（路径相对 `xqkeji` 扩展源码仓根，本仓库只有二进制、不含这些文件）。这是出 8.6 二进制之前必须改的一处。

另有三条不是 8.6 独有、但会卡住平台层验收：

- PIE 装 mongodb 时默认取上游预编译资产，那份 `libmongoc SSL => disabled`，连 SCRAM-SHA-256 认证的 MongoDB 会抛 `AuthenticationException: The SCRAM_SHA_256 authentication mechanism requires libmongoc built with ENABLE_SSL`。要强制源码编译：`pie install mongodb/mongodb-extension --suppress-download-url-method=pre-packaged-binary --with-mongodb-ssl=openssl`（另需 `libssl-dev`），并在构建里断言 `php --ri mongodb` 的输出含 `libmongoc SSL => enabled`，否则让构建失败。
- **zephir_parser 在 8.6 上没有现成安装通道**：`pecl` 已被删，PIE 索引里也搜不到（`pie search zephir` 返回 `No packages found`），只能从上游源码编。实测 `v2.12.0`（与 8.5 镜像里那份同版本）在 8.6.1 ZTS 上 `phpize && ./configure && make` 全部通过，装完 `zephir_parse_file()` 存在。注意它是为了跟 8.5 镜像保持模块面一致才装：用 `nm -D --undefined-only` 读本仓库 `xqkeji.so`，125 个未定义符号全是 `zend_` / `php_` 内核符号，含 zephir 的为 0，扩展本身并不链接它。
- phpredis 6.3.0 在 8.6 编译失败（就是上面第 4 条那个 `XtOffsetOf`），但 **6.4.0 起源码已不再用该宏**（实测 `git clone -b 6.4.0` 后全仓 grep 命中 0 处），`pie install "phpredis/phpredis:^6.4"` 直接编译通过。
