<cfcomponent restPath="/auth" rest="true">
	<cffunction name="login" access="remote" returntype="string"
		httpMethod="POST" restPath="login" consumes="application/json" produces="application/json">
		<cfargument name="body" type="struct" required="true" restargsource="body">

		<cftry>
			<cfset var validation = validateUserStruct(arguments.body)>
			<cfif NOT validation.isValid>
				<cfset restSetResponse({ status: 400, content: { "errors": validation.errors }})>
				<cfreturn structNew()>
			</cfif>
	
			<cfif arguments.body.username NEQ "admin" OR arguments.body.password NEQ "1234">
				<cfset restSetResponse({ status: 401, content: { "error": "Credenciales invalidas" }})>
				<cfreturn structNew()>
			</cfif>
			<cfset payload = {
				"sub": "1234567890",
				"name": arguments.body.username,
				"admin": true,
				"iat": dateAdd("n", -30, now()),
				"exp": dateAdd("n", 30, now())
			}>
			<cfset secretKey = application.env.JWT_SECRET>
			<cfset keyBytes = charsetDecode(secretKey, "utf-8")>
			<cfset keyObj = createObject("java", "javax.crypto.spec.SecretKeySpec").init(keyBytes, "HmacSHA256")>
	
			<cfset config = {
				"algorithm" : "HS256",
				"generateIssuedAt" : true,
				"generateJti" : true
			}>
			<cfset token = createSignedJWT(payload, keyObj, config)>
			<cfset restSetResponse({ status: 200, content: token })>
			<cfreturn token>
			<cfcatch type="any" name="e">
                <cfdump var="#e#" label="JWT Error Details">
				<cfset restSetResponse({ status: 400, content: e.message })>
				<cfreturn e.message>
			</cfcatch>
		</cftry>
	</cffunction>

	<!--- Helper para validar datos de usuario --->
	<cffunction name="validateUserStruct" access="private" returntype="struct">
		<cfargument name="userData" type="struct" required="true">

		<cfset var result = { isValid: true, errors: [] }>

		<!-- Validar usuario -->
		<cfif NOT structKeyExists(arguments.userData, "username") OR len(trim(arguments.userData.username)) EQ 0>
			<cfset result.isValid = false>
			<cfset arrayAppend(result.errors, "El usuario es obligatorio")>
		</cfif>

		<!-- Validar contraseña -->
		<cfif NOT structKeyExists(arguments.userData, "password") OR len(trim(arguments.userData.password)) EQ 0>
			<cfset result.isValid = false>
			<cfset arrayAppend(result.errors, "La contraseña es obligatoria")>
		</cfif>

		<cfreturn result>
	</cffunction>
</cfcomponent>