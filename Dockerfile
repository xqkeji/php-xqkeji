#xqkeji 低代码开发框架运行镜像
#
# 基础镜像：php 官方镜像（php-fpm），PHP 小版本由 ARG PHP_BRANCH 决定。
# 框架扩展 xqkeji.so 直接来自本仓库工作树，不从任何外部地址取扩展包，
# 因此镜像里的扩展版本与当前 checkout 的 tag 严格一致。
#
# 两个镜像共用这一个构建文件：fpm 阶段就是原来的 php-fpm 镜像，rr 阶段在它之上
# 只多加一层 RoadRunner 二进制，扩展与工具链因此不可能和 fpm 镜像漂移。
# 自动构建：打 vX.Y.Z 形式的 tag 即由 .github/workflows/docker.yml 发布
#   xqkeji/xqkeji    （正式版标签 + php8.5 + latest）
#   xqkeji/rr-xqkeji （同一套版本号，跑 RoadRunner）
# main 分支的提交只发布各自的 edge 标签，用于验证 Dockerfile 与工具链改动。

# 只声明给 FROM 用，故放在第一条指令；命名成 PHP_BRANCH 而不是 PHP_VERSION，
# 是因为基础镜像已自带 ENV PHP_VERSION，同名 ARG 会让 RUN 里的 ${PHP_VERSION}
# 取到基础镜像的值而不是这里传的值。
ARG PHP_BRANCH=8.5
# RoadRunner 版本：直接当官方镜像的 tag 用（实测 tag 3.3.2 的镜像里
# org.opencontainers.image.version 就是 3.3.2，二进制与 Releases 资产字节一致）。
# 升级只改这一行。
ARG RR_VERSION=3.3.2
FROM php:${PHP_BRANCH}-fpm AS fpm

# 编译型扩展的依赖工具链（PIE 现场编译扩展也需要 autoconf/automake/libtool/m4）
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

# Composer 不钉版本：installer 的默认通道就是最新 stable
# （官方下载页原文："By default the installer and composer self-update will
# download the latest stable version only"）。
RUN set -eux; \
    curl -fsSL --retry 3 \
        https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions \
        -o /usr/local/bin/install-php-extensions; \
    chmod +x /usr/local/bin/install-php-extensions; \
    \
    install-php-extensions \
        redis \
        zip \
        gd \
        mongodb \
        zephir_parser \
        pdo_mysql \
        sockets \
    ; \
    \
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
# 安装框架扩展 xqkeji
# xqkeji.so / LICENSE.md / NOTICES 都在本仓库工作树里，随 checkout 进入构建上下文，
# 不再从 gitcode 或 GitHub 归档下载（gitcode 只是国内镜像，且归档通道会按出口 IP
# 反爬，构建机上取不到包）。
# 该扩展以「双重授权」（开源免费 / 商业授权）发布，二进制内含第三方组件
# Phalcon(BSD-3-Clause) 与 Zephir(MIT)。按授权要求，分发镜像时必须保留
# LICENSE.md 与 NOTICES，故一并拷入镜像供合规查阅。
#
# 扩展目录必须用 php-config --extension-dir 取：php 官方镜像并没有
# PHP_EXTENSION_DIR 这个环境变量（翻它的 Dockerfile 只有 PHP_INI_DIR、
# PHP_VERSION 等），写成 ${PHP_EXTENSION_DIR} 会展开成空串，.so 被装到根目录 /，
# 而下面的 php -m 检查正好会把这种装法当场判失败。
# ---------------------------------------------------------------------------
COPY xqkeji.so LICENSE.md NOTICES /tmp/xqkeji/
RUN set -eux; \
    ext_dir="$(php-config --extension-dir)"; \
    install -m 0755 /tmp/xqkeji/xqkeji.so "${ext_dir}/xqkeji.so"; \
    docker-php-ext-enable xqkeji; \
    mkdir -p /usr/local/share/licenses/xqkeji; \
    cp /tmp/xqkeji/LICENSE.md /tmp/xqkeji/NOTICES /usr/local/share/licenses/xqkeji/; \
    rm -rf /tmp/xqkeji; \
    php -m | grep -iw xqkeji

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
# 基底直接是上面的 fpm 阶段，因此系统工具链、install-php-extensions 装的 7 个扩展、
# Composer/PIE、以及 xqkeji.so 与 fpm 镜像逐字节相同 —— 这两者的差异只有 SAPI 和
# 末尾这一层。不需要为 RoadRunner 单独编译扩展：官方 php 镜像的 -fpm 与 -cli 都是
# NTS（ZTS 关闭）构建，且 fpm 镜像里 make install 一并装了 /usr/local/bin/php，
# RoadRunner 的 worker 正是以独立进程调用这个 CLI 二进制（需要 ZTS 的是 FrankenPHP
# 那种把 PHP 嵌进 Go 进程的方案，与这里无关）。仓库里发布的 xqkeji.so 是
# NTS/API20250925 那一份，两个镜像共用。
# ---------------------------------------------------------------------------

# rr 二进制取自官方镜像，不去 GitHub Releases 下资产：
#   - 走的是与 php:8.5-fpm 同一条镜像仓库通道，本机能配加速器，CI 也不必等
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
    php -m | grep -iw xqkeji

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
