# Knowledge Lab 0.1 seed
脱敏通用站点种子，无个人题库、凭据、外部 CDN 或网络请求。打开 index.html 即可体验。实际生产使用稳定本地路径以保证浏览器存储；测试后勿清除浏览器数据。content.js 是受信任本地发布器从 JSON 生成的 window.LAB_CONTENT 赋值文件，不接收任意 JS；用户数据字段只通过 textContent 渲染。仅包含两道虚构示范题。题目/变式共享 source_id，实际答题事件独立追加，不能用候选冒充真实作答。临时画布不持久化。复习调度仍由既有 Knowledge Garden 管理。
## 内容契约
schema=1; questions[]: id(string stable), revision(integer), title, topic, material, prompt, kind(choice|number), choices[](choice), answer(0-based choice index or numeric), unit, tolerance(number, optional), explanation, source_id; wrong_sources[]: id, title, original, source_ref. 私人历史原题与错答正文仅在私有仓/本地。新题必须使用稳定 ID；修改答案时增 revision；不重置历史。attempts 导出 schema=1 kind=lab-attempts; 每条含 id、question_id、revision、source_id、topic、mode、answer、answer_text、correct、confidence、reasoning、elapsed_ms、answered_at。导出是完整本机副本，同步按 id 幂等追加，绝不以旧文件覆盖新历史。
## 日常演化
应用代码与 content/*.json、records/ 分离。私有项目固定运行分支由上游维护，执行端一次建立稳定路径的本地更新启动器，使用正常快进或安全读取固定版本；离线继续用已有版本。无需云密钥、外网端口、付费服务或新的记忆调度。数据 JS 在本地根据已验证 JSON 生成，不 eval。站点更新不删除本地存储。使用已有 GitHub 协作权限，任何权限问题报告，不扩大。实际答题导出接入私有回流，允许一键保存文件；若浏览器不能静默写入，保留一次导出操作，不假装自动回流。上游以后直接改私有项目代码或内容，按实际读回的分支/SHA 工作。
