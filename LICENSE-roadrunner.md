# RoadRunner 二进制许可 / RoadRunner binary license

`Dockerfile` 的 `rr` 阶段会把官方 RoadRunner 二进制装进镜像（`/usr/local/bin/rr`），
该二进制以 MIT 许可分发，原文如下。上游：<https://github.com/roadrunner-server/roadrunner>，
所取版本见 `Dockerfile` 的 `ARG RR_VERSION`。

本框架自身的许可与第三方声明见 `LICENSE.md` 与 `NOTICES`，与本文件互不影响。

The `rr` stage of the Dockerfile bundles the official RoadRunner binary, which is
distributed under the MIT license reproduced below. The framework's own license and
third-party notices are in `LICENSE.md` and `NOTICES`, unaffected by this file.

--------------------------------------------------------------------------------

MIT License

Copyright (c) 2020 Spiral Scout

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
