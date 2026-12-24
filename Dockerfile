#xqkeji 低代码开发框架运行镜像
#
# 基础镜像：php 官方镜像（php-fpm），PHP 小版本由 ARG PHP_BRANCH 决定。
# 平台层只支持 PHP 8.6 及以上，8.5 那条线已废弃（原因见 README「PHP 8.6 平台层实测」）：
# 8.6 删掉了镜像里的 pecl/pear/peardev 与内置 mbstring，装扩展的通道整个换过一套。
# 框架扩展 xqkeji.so 直接来自本仓库工作树，不从任何外部地址取扩展包，
# 因此镜像里的扩展版本与当前 checkout 的 tag 严格一致。
#
# 两个镜像共用这一个构建文件：fpm 阶段就是原来的 php-fpm 镜像，rr 阶段在它之上
# 只多加一层 RoadRunner 二进制，扩展与工具链因此不可能和 fpm 镜像漂移。
# 自动构建：打 vX.Y.Z 形式的 tag 即由 .github/workflows/docker.yml 发布
#   xqkeji/xqkeji    （正式版标签 + php8.6 + latest）
#   xqkeji/rr-xqkeji （同一套版本号，跑 RoadRunner）
# main 分支的提交只发布各自的 edge 标签，用于验证 Dockerfile 与工具链改动。

# 只声明给 FROM 用，故放在第一条指令；命名成 PHP_BRANCH 而不是 PHP_VERSION，
# 是因为基础镜像已自带 ENV PHP_VERSION，同名 ARG 会让 RUN 里的 ${PHP_VERSION}
# 取到基础镜像的值而不是这里传的值。
# 这一行必须与工作树里那份 xqkeji.so / php_xqkeji.dll 的 ZEND_MODULE_API_NO 对齐，
# 且两份二进制都得是 ZTS 构建：档位或小版本对不上（如 8.5 的 NTS/API20250925）在 8.6 上
# 装载会报 undefined symbol: file_globals，下面 fpm 阶段的 extension_loaded("xqkeji")
# 断言正是把这种装法当场判失败的守卫。
ARG PHP_BRANCH=8.6
# RoadRunner 版本：直接当官方镜像的 tag 用（实测 tag 3.3.2 的镜像里
# org.opencontainers.image.version 就是 3.3.2，二进制与 Releases 资产字节一致）。
# 升级只改这一行。
ARG RR_VERSION=3.3.2
FROM php:${PHP_BRANCH}-fpm AS base

# 编译型扩展的依赖工具链（PIE 现场编译扩展也需要 autoconf/automake/libtool/m4）。
# 四个 lib*-dev 是给下面那层用的：libwebp/libavif 给 gd 的两个开关、libonig 给
# mbstring（8.6 的官方镜像不再内置它）、libssl 给 mongodb 的源码编译。
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        autoconf \
        automake \
        libtool \
        m4 \
        pkg-config \
        gcc \
        g++ \
        make \
        git \
        unzip \
        zip \
        libpng-dev \
        libfreetype-dev \
        libjpeg-dev \
        libxml2-dev \
        libzip-dev \
        libwebp-dev \
        libavif-dev \
        libonig-dev \
        libssl-dev \
        libstdc++6 \
        file \
        vim \
    ; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# CLI php.ini
RUN printf "# composer php cli ini settings\n\
date.timezone=UTC\n\
memory_limit=-1\n\
opcache.enable_cli=1\n\
" > $PHP_INI_DIR/php-cli.ini

ENV COMPOSER_ALLOW_SUPERUSER=1
ENV COMPOSER_HOME=/tmp

# 8.6 起官方镜像删掉了 /usr/local/bin/{pecl,pear,peardev}，install-php-extensions 这类
# 走 PECL 的通道会 `pecl: not found` 而退出 127，所以这里只用镜像自带的
# docker-php-ext-* 装 bundled 扩展，PECL 那几个（redis/mongodb）交给下面的 PIE。
#
#   - gd 的 --with-* 必须显式给：不写就静默少掉 freetype/webp/avif
#     （实测与 8.5 发布镜像的差集就是这三项）。
#   - mbstring 也要自己装：8.6 的 configure 命令里没有 --enable-mbstring（8.5 有），
#     它不再是基础镜像自带项。补它要上面的 libonig-dev。
#
# Composer 不钉版本：installer 的默认通道就是最新 stable
# （官方下载页原文："By default the installer and composer self-update will
# download the latest stable version only"）。
RUN set -eux; \
    docker-php-ext-configure gd --with-jpeg --with-freetype --with-webp --with-avif; \
    docker-php-ext-install \
        mbstring \
        zip \
        gd \
        pdo_mysql \
        sockets \
    ; \
    curl -fsSL --retry 3 -o /tmp/installer.php https://getcomposer.org/installer; \
    php /tmp/installer.php --no-ansi --install-dir=/usr/bin --filename=composer; \
    composer --ansi --version --no-interaction; \
    composer diagnose || true; \
    rm -rf /tmp/*

# ---------------------------------------------------------------------------
# 安装 PIE（PHP Installer for Extensions，PECL 的官方替代工具）
# 发布页：https://github.com/php/pie/releases
# 以 PHAR 形式装到 /usr/local/bin/pie，容器内可直接用：
#   pie install <vendor>/<package>        例如 pie install xdebug/xdebug
#   pie search <term> / pie show / pie upgrade
# PIE 需要 PHP >= 8.1、zip 或 git、以及上面装好的 autoconf/automake/libtool/m4/
# make/gcc；phpize 与 php-config 由 php 官方镜像自带。
# 不钉版本：走官方 latest 端点，构建时取当时的最新 stable。
# ---------------------------------------------------------------------------
RUN set -eux; \
    curl -fsSL --retry 3 \
        "https://github.com/php/pie/releases/latest/download/pie.phar" \
        -o /usr/local/bin/pie; \
    chmod 0755 /usr/local/bin/pie; \
    pie --version

# ---------------------------------------------------------------------------
# PECL 系扩展（redis / mongodb）与没有任何安装通道的 zephir_parser，全部走源码编。
#
# 每一条都来自本机 php:8.6 的实测，结论详见 README「PHP 8.6 平台层实测」：
#   - mongodb 走 PIE 默认通道会取上游预编译资产，那份 libmongoc SSL => disabled，
#     连 SCRAM-SHA-256 认证的 MongoDB 会抛 AuthenticationException，必须强制源码
#     编译并带 --with-mongodb-ssl=openssl（需要上面的 libssl-dev）。
#   - phpredis 6.3.0 因 Zend 头文件删掉 XtOffsetOf 编译失败，6.4.0 起源码已不用该宏
#     （实测 clone 6.4.0 后全仓 grep 命中 0 处），故钉 ^6.4 而不是回退 dev 分支。
#   - zephir_parser 既没有 pecl，也不在 PIE 索引里（实测 pie search zephir 返回
#     No packages found），只能从上游源码编。版本钉 v2.12.0，与 8.5 镜像里
#     install-php-extensions 装的那一份同版本；clone 带三次重试，因为构建机对
#     github.com 的 TLS 抖动明显多于 api/raw 域名，实测同一个 clone 会偶发 exit 128。
# ---------------------------------------------------------------------------
RUN set -eux; \
    pie --no-interaction install mongodb/mongodb-extension \
        --suppress-download-url-method=pre-packaged-binary \
        --with-mongodb-ssl=openssl; \
    pie --no-interaction install "phpredis/phpredis:^6.4"; \
    \
    for i in 1 2 3; do \
        git clone --depth 1 -b v2.12.0 \
            https://github.com/phalcon/zephir-parser /tmp/zephir-parser && break; \
        echo "clone 失败，重试 $i/3"; \
        rm -rf /tmp/zephir-parser; \
        sleep 5; \
    done; \
    cd /tmp/zephir-parser; \
    phpize; \
    ./configure; \
    make -j"$(nproc)"; \
    make install; \
    rm -rf /tmp/zephir-parser; \
    docker-php-ext-enable zephir_parser

# ---------------------------------------------------------------------------
# 装完必检：逐项断言模块面与 gd 能力，而不是等运行期报「undefined function」。
# 上一节那些坑里最阴的一类是「基础镜像换了小版本就悄悄少一个扩展」——mbstring 就是
# 这么掉的，它不在本仓库任何扩展清单里，配方 diff 完全看不出来，只有这种断言拦得住。
# 最后一条断言档位：上游在 8.5 -> 8.6 之间把 fpm 档从 NTS 翻成了 ZTS，翻回去也一样，
# 而 NTS 的 php-fpm 只会让下一阶段的装载报 undefined symbol: file_globals，
# 报错完全指不到「档位」这个原因上。
# ---------------------------------------------------------------------------
RUN set -eux; \
    php -r 'foreach (["mbstring", "redis", "zip", "gd", "pdo_mysql", "sockets", "mongodb", "zephir_parser"] as $e) { if (!extension_loaded($e)) { fwrite(STDERR, "缺少扩展: {$e}\n"); exit(1); } }'; \
    php -r '$i = gd_info(); foreach (["JPEG Support", "PNG Support", "FreeType Support", "WebP Support", "AVIF Support"] as $k) { if (empty($i[$k])) { fwrite(STDERR, "gd 缺少: {$k}\n"); exit(1); } }'; \
    php -r 'if (!str_contains((string) shell_exec("php --ri mongodb"), "libmongoc SSL => enabled")) { fwrite(STDERR, "mongodb 的 libmongoc 未启用 SSL，连不上 SCRAM-SHA-256 认证的 MongoDB\n"); exit(1); }'; \
    php -r 'if (!ZEND_THREAD_SAFE) { fwrite(STDERR, "基础镜像不是 ZTS 构建：本扩展只发 ZTS 二进制\n"); exit(1); } printf("扩展面检查通过 PHP=%s zts=%d\n", PHP_VERSION, (int) ZEND_THREAD_SAFE);'

# ---------------------------------------------------------------------------
# fpm 阶段从 base 起，只多做下面这件「装 xqkeji 扩展」的事。
# 拆出 base 是为了 --target base 单独造一个不装 xqkeji 的平台层镜像：换 PHP 小版本时
# 扩展二进制还没出来，这一档就能先把工具链与模块面验掉。
# ---------------------------------------------------------------------------
FROM base AS fpm

# ---------------------------------------------------------------------------
# 安装框架扩展 xqkeji
# xqkeji.so / LICENSE.md / NOTICES 都在本仓库工作树里，随 checkout 进入构建上下文，
# 不再从 gitcode 或 GitHub 归档下载（gitcode 只是国内镜像，且归档通道会按出口 IP
# 反爬，构建机上取不到包）。
# 该扩展以「双重授权」（开源免费 / 商业授权）发布，二进制内含第三方组件
# Phalcon(BSD-3-Clause) 与 Zephir(MIT)。按授权要求，分发镜像时必须保留
# LICENSE.md 与 NOTICES，故一并拷入镜像供合规查阅。
#
# 本扩展只支持 ZTS 档的 .so：官方 php:8.6-fpm 带 --enable-zts，扩展目录是
# no-debug-zts-20261112；NTS 构建的 .so 装上去会报 undefined symbol: file_globals
# （ZTS 侧导出的是 file_globals_id）。换小版本必须重编二进制，改不了配方。
#
# 扩展目录必须用 php-config --extension-dir 取：php 官方镜像并没有
# PHP_EXTENSION_DIR 这个环境变量（翻它的 Dockerfile 只有 PHP_INI_DIR、
# PHP_VERSION 等），写成 ${PHP_EXTENSION_DIR} 会展开成空串，.so 被装到根目录 /。
#
# 装载与否用 extension_loaded 断言，不用 php -m | grep：加载失败时 PHP 会把
# "Unable to load dynamic library 'xqkeji'" 这条 Warning 打到 stdout，里面正含
# 扩展名，grep 匹配上就以 0 退出，构建会带着一个装不上的扩展通过。
# ---------------------------------------------------------------------------
COPY xqkeji.so LICENSE.md NOTICES /tmp/xqkeji/
RUN set -eux; \
    ext_dir="$(php-config --extension-dir)"; \
    install -m 0755 /tmp/xqkeji/xqkeji.so "${ext_dir}/xqkeji.so"; \
    docker-php-ext-enable xqkeji; \
    mkdir -p /usr/local/share/licenses/xqkeji; \
    cp /tmp/xqkeji/LICENSE.md /tmp/xqkeji/NOTICES /usr/local/share/licenses/xqkeji/; \
    rm -rf /tmp/xqkeji; \
    php -r 'if (!extension_loaded("xqkeji")) { fwrite(STDERR, "xqkeji 未装载：.so 与基础镜像的 PHP 小版本或 TS 档位不匹配\n"); exit(1); }'

# 镜像许可元数据：标注 xqkeji 扩展为双重授权（非 OSI 开源），授权全文随镜像分发。
# IMAGE_VERSION 由 CI 按「扩展版本-PHP全版本」自动传入（见 workflows/docker.yml），
# 本地直接构建时保持 dev。
ARG IMAGE_VERSION=dev
LABEL org.opencontainers.image.licenses="proprietary" \
      org.opencontainers.image.source="https://github.com/xqkeji/php-xqkeji" \
      org.opencontainers.image.version="${IMAGE_VERSION}" \
      xqkeji.license="dual: open-source(OSI) OR commercial; see /usr/local/share/licenses/xqkeji/LICENSE.md"

WORKDIR /var/www/html
CMD ["php-fpm"]

# ---------------------------------------------------------------------------
# rr 阶段：RoadRunner 运行镜像（发布为 xqkeji/rr-xqkeji）
#
# 基底直接是上面的 fpm 阶段，因此系统工具链、上面那两层装的 8 个扩展、Composer/PIE
# 与 xqkeji.so 都跟 fpm 镜像逐字节相同 —— 两者的差异只有 SAPI 和末尾这一层。不需要
# 为 RoadRunner 单独编译扩展：worker 是以独立进程调用镜像里的 CLI php，而官方镜像的
# -fpm 与 -cli 出自同一次构建，档位一致（8.6 的 -fpm 与 -cli 都是 ZTS，见 README
# 「PHP 8.6 平台层实测」第 1 条；php:8.6-nts 那档没有 php-fpm 二进制，是 CLI 专用档）。
# 本扩展只发 ZTS 一份，rr 也就没有「换 NTS CLI」这条路了。顺带的收益：把 PHP 嵌进 Go
# 进程、只有 ZTS 构建可用的 FrankenPHP，从此也能用本扩展。
# ---------------------------------------------------------------------------

# rr 二进制取自官方镜像，不去 GitHub Releases 下资产：
#   - 走的是与 php 基础镜像同一条镜像仓库通道，本机能配加速器，CI 也不必等
#     github.com 的 release 下载（实测本地对它的 TLS 抖动明显多于 api/raw 域名）
#   - buildx 按目标平台自动挑架构，不用拿 TARGETARCH 去拼资产名
#     （Releases 的资产名里带版本号，v3.3.2 的是 roadrunner-3.3.2-linux-amd64.tar.gz）
#   - 版本由镜像 tag 钉住。rr 只是取二进制的构建期来源，不进最终镜像的层，
#     最终 rr 镜像仍是 fpm 阶段之上加一层
# 官方镜像里没有 LICENSE 文件（实测全盘 find 无命中），MIT 声明由仓库里的
# LICENSE-roadrunner.md 提供，分发 rr 二进制必须随镜像带上，故落盘到
# /usr/local/share/licenses/roadrunner/。
FROM ghcr.io/roadrunner-server/roadrunner:${RR_VERSION} AS rr-bin

FROM fpm AS rr
COPY --from=rr-bin --chmod=0755 /usr/bin/rr /usr/local/bin/rr
COPY LICENSE-roadrunner.md /usr/local/share/licenses/roadrunner/LICENSE
RUN set -eux; \
    rr -v; \
    php -r 'exit(extension_loaded("xqkeji") ? 0 : 1);'

# RoadRunner 自带 HTTP 服务，取代原来的 nginx + php-fpm 组合：
# 8080 是 http 插件对外端口，2112 是 metrics。rpc 默认 127.0.0.1:6001 只在容器内。
EXPOSE 8080 2112

# 配置文件由宿主项目提供，约定放在挂到 /var/www/html 的项目根（WORKDIR/.rr.yaml）。
# 镜像里刻意不预置 yaml：RR 3.x 的 server.command 要指向应用侧的 worker 桥接脚本，
# 预置一份指向不存在文件的配置只会让容器启动即失败，不如把要求写在这里说清楚。
# 宿主侧至少要有（键名按 RoadRunner 3.x 的配置样例）：
#   http.address: 0.0.0.0:8080 —— 样例默认写 127.0.0.1，容器里必须改成 0.0.0.0
#   server.command: "php psr-worker.php"
#   server.env: 要进 worker 的环境变量在这里显式给出（默认是空 map）
#   http.pool.max_jobs: 非 0（默认 0 为不限制）—— worker 是常驻进程，PHP 的
#     RSHUTDOWN 不会每请求触发，靠定期重启兜住框架侧的跨请求残留与内存增长
# 静态文件走 http.static（dir / allow / forbid）：官方样例里写的是 allow: [".txt", ".php"]，
# 照抄进生产就等于把源码当静态资源发出去，`.php` 必须从 allow 去掉、或整段删掉不 serve。
CMD ["/usr/local/bin/rr", "serve", "-c", "/var/www/html/.rr.yaml"]
