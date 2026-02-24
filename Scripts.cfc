component {

    // Inicializamos el almacenamiento en el ámbito de la solicitud
    if (!structKeyExists(request, "scripts")) {
        request.scripts = [];
    }

    public static any function load(required array scripts) {
        for (local.script in arguments.scripts) {
            local.transformed = transform(local.script);
            if (!isNull(local.transformed)) {
                arrayAppend(request.scripts, local.transformed);
            }
        }
    }

    private static any function transform(required struct script) {
        // Validar que 'src' exista
        if (!structKeyExists(arguments.script, "src") || len(trim(arguments.script.src)) == 0) {
            return null;
        }

        local.html_script = '<script';

        // Agregar atributos opcionales
        if (structKeyExists(arguments.script, "type") && len(arguments.script.type)) {
            local.html_script &= ' type="' & encodeForHTMLAttribute(arguments.script.type) & '"';
        }

        local.html_script &= ' src="' & encodeForHTMLAttribute(arguments.script.src) & '"';

        if (structKeyExists(arguments.script, "integrity") && len(arguments.script.integrity)) {
            local.html_script &= ' integrity="' & encodeForHTMLAttribute(arguments.script.integrity) & '"';
        }

        if (structKeyExists(arguments.script, "crossorigin") && len(arguments.script.crossorigin)) {
            local.html_script &= ' crossorigin="' & encodeForHTMLAttribute(arguments.script.crossorigin) & '"';
        }

        local.html_script &= '></script>' & chr(13) & chr(10);

        return local.html_script;
    }

    public static void function execute() {
        if (structKeyExists(request, "scripts")) {
            for (local.script in request.scripts) {
                writeOutput(local.script);
            }
        }
    }
}