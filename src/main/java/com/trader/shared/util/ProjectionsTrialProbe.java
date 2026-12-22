package com.trader.shared.util;

import com.google.gson.JsonObject;
import okhttp3.HttpUrl;

/**
 * Projections CI 試驗（githubnext/projections#349）PR head 端的變更：新增一個用到 OkHttp 和 Gson 的類別，
 * 讓 merge base 和 head 的 OpenRewrite data tables 有差異可比。不會合併。
 */
final class ProjectionsTrialProbe {

    private ProjectionsTrialProbe() {
    }

    static JsonObject describe(HttpUrl url) {
        JsonObject json = new JsonObject();
        json.addProperty("host", url.host());
        json.addProperty("path", url.encodedPath());
        return json;
    }
}
