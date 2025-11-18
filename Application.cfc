component {
    this.name = "MiApp ColdFusion v1";
    this.defaultDatasource = "mybd";
    this.datasource = "mybd";
    this.applicationTimeout = createTimeSpan(0,2,0,0);
    this.sessionManagement = true;

    function onApplicationStart() {
        application.env = {};

        envContent = fileRead(ExpandPath(".env"));

        envLines = listToArray(envContent, chr(10));

        for (line in envLines) {
            if (len(trim(line)) GT 0 AND find("=", line)) {
                key   = trim(listFirst(line, "="));
                value = trim(listLast(line, "="));
                application.env[key] = value;
            }
        }

    }

    public boolean function onRequestStart(required string targetPage) {
        try {
            local.httpRequest = GetHttpRequestData(false);
            local.requestHeaders = local.httpRequest.headers;
            var publicPaths = [
                "/auth/login",
                "/users/",
                "/customers/",
                "/views/users.cfm",
                "/views/home.cfm",
                "/index.cfm",
            ];

            for (var path in publicPaths) {
                if (findNoCase(path, cgi.path_info)) {
                    return true;
                }
            }
    
            if (!structKeyExists(local.requestHeaders, "Authorization")) {
                restSetResponse({ status: 401, content: { "error": "Token requerido"}});
                return false;
            }
    
            var token = trim(replace(local.requestHeaders["Authorization"], "Bearer", "", "all"));
            var secretKey = application.env.JWT_SECRET;
            var keyBytes = charsetDecode(secretKey, "utf-8");
            var keyObj = createObject("java", "javax.crypto.spec.SecretKeySpec").init(keyBytes, "HmacSHA256");

            var payload = verifySignedJWT(token, keyObj, {clockSkew:1, returntype:"plaintext/struct"});

            if (payload.exp LT now()) {
                restSetResponse({ status: 401, content: { "error": "Token expirado"}});
                return false;
            }

            return true;
        } catch(any e) {
            cfdump(var=e, label="Error in onRequestStart");
            writeLog(file="myapp", text=e.message, type="Error");
            restSetResponse({ status: 401, content: { "error": "Token inválido"}});
            return false;
        }
    }

    public void function onError(any exception) {
        // Log all unhandled errors
        cflog(text="An error occurred: " & exception.message & " " & exception.detail, file="application_error");
    }
}