<cfcomponent restpath="/userstag" rest="true">

	<!--- GET /rest/api/users --->
	<cffunction name="getUsers" access="remote" returntype="array"
		httpmethod="GET" restpath="" produces="application/json">
		<cfquery name="users">
			SELECT
			    *
			FROM
			    users
		</cfquery>

		<cfreturn queryToArray(users)>
	</cffunction>

	<!--- GET /rest/api/users/{id} --->
	<cffunction name="getUser" access="remote" returntype="struct"
		httpmethod="GET" restpath="{id}" produces="application/json">
		<cfargument name="id" type="numeric" required="true" restargsource="Path">

		<cfquery name="user">
			SELECT
			    *
			FROM
			    users
			WHERE
			    id = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
		</cfquery>

		<cfif user.recordCount eq 0>
			<cfset restSetResponse({
				status: 404,
				content: {error: "User not found"}
			})>
			<cfreturn structNew()>
		</cfif>

		<cfreturn queryRowToStruct(user, 1)>
	</cffunction>

	<!--- CREATE: POST /rest/api/users --->
	<cffunction name="createUser" access="remote" returntype="struct"
		httpmethod="POST" restpath="" consumes="application/json" produces="application/json">
		<cfargument name="body" type="struct" required="true" restargsource="body">

		<!-- Validar -->
		<cfset var validation = validateUserStruct(arguments.body)>
		<cfif NOT validation.isValid>
			<cfset restSetResponse({status:400, content:{errors=validation.errors}})>
			<cfreturn structNew()>
		</cfif>


		<cfquery>
			INSERT INTO
			    users (name, email)
			VALUES
			    (<cfqueryparam value="#arguments.body.name#" cfsqltype="cf_sql_varchar">, <cfqueryparam value="#arguments.body.email#" cfsqltype="cf_sql_varchar">)
		</cfquery>

		<cfset var newUser = {
			name = arguments.body.name,
			email = arguments.body.email
		}>

		<cfset restSetResponse({
			status: 201,
			content: newUser
		})>
		<cfreturn structNew()>
	</cffunction>

	<!--- UPDATE: PUT /rest/api/users/{id} --->
	<cffunction name="updateUser" access="remote" returntype="struct"
		httpmethod="PUT" restpath="{id}" consumes="application/json" produces="application/json">
		<cfargument name="id" type="numeric" required="true" restargsource="Path">
		<cfargument name="body" type="struct" required="true" restargsource="body">

		<!-- Validar existencia -->
		<cfquery name="checkUser">
			SELECT
			    id
			FROM
			    users
			WHERE
			    id = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif checkUser.recordCount EQ 0>
			<cfset restSetResponse({status:404, content:{error="Usuario no encontrado"}})>
			<cfreturn structNew()>
		</cfif>

		<!-- Validar datos -->
		<cfset var validation = validateUserStruct(arguments.body)>
		<cfif NOT validation.isValid>
			<cfset restSetResponse({status:400, content:{errors=validation.errors}})>
			<cfreturn structNew()>
		</cfif>


		<cfquery>
			UPDATE users
			SET
			    name = <cfqueryparam value="#arguments.body.name#" cfsqltype="cf_sql_varchar">,
			    email = <cfqueryparam value="#arguments.body.email#" cfsqltype="cf_sql_varchar">
			WHERE
			    id = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
		</cfquery>

		<cfset var updatedUser = {
			id = arguments.id,
			name = arguments.body.name,
			email = arguments.body.email
		}>

		<cfreturn updatedUser>
	</cffunction>

	<!--- DELETE: DELETE /rest/api/users/{id} --->
	<cffunction name="deleteUser" access="remote" returntype="struct"
		httpmethod="DELETE" restpath="{id}" produces="application/json">
		<cfargument name="id" type="numeric" required="true" restargsource="Path">

		<!-- Validar existencia -->
		<cfquery name="checkUser">
			SELECT
			    id
			FROM
			    users
			WHERE
			    id = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
		</cfquery>
		<cfif checkUser.recordCount EQ 0>
			<cfset restSetResponse({status:404, content:{error="Usuario no encontrado"}})>
			<cfreturn {}>
		</cfif>

		<cfquery>
			DELETE FROM users
			WHERE
			    id = <cfqueryparam value="#arguments.id#" cfsqltype="cf_sql_integer">
		</cfquery>

		<cfset restSetResponse({
			status: 204,
			content: {message="Usuario Eliminado"}
		})>
		<cfreturn structNew()>
	</cffunction>


	<!--- Helper function to convert query row to struct --->
	<cffunction name="queryRowToStruct" access="private" returntype="struct">
		<cfargument name="qry" type="query" required="true">
		<cfargument name="row" type="numeric" required="true">

		<cfset var result = {}>
		<cfloop list="#arguments.qry.columnList#" index="col">
			<cfset result[lcase(col)] = arguments.qry[col][arguments.row]>
		</cfloop>

		<cfreturn result>
	</cffunction>

	<!--- Helper function to convert query to array of structs --->
	<cffunction name="queryToArray" access="private" returntype="array">
		<cfargument name="qry" type="query" required="true">

		<cfset var result = []>
		<cfloop from="1" to="#arguments.qry.recordCount#" index="i">
			<cfset arrayAppend(result, queryRowToStruct(arguments.qry, i))>
		</cfloop>

		<cfreturn result>
	</cffunction>

	<!--- Helper para validar datos de usuario --->
	<cffunction name="validateUserStruct" access="private" returntype="struct">
		<cfargument name="userData" type="struct" required="true">

		<cfset var result = {isValid=true, errors=[]}>

		<!-- Validar nombre -->
		<cfif NOT structKeyExists(arguments.userData, "name") OR len(trim(arguments.userData.name)) EQ 0>
			<cfset result.isValid = false>
			<cfset arrayAppend(result.errors, "El nombre es obligatorio")>
		</cfif>

		<!-- Validar email -->
		<cfif NOT structKeyExists(arguments.userData, "email") OR len(trim(arguments.userData.email)) EQ 0>
			<cfset result.isValid = false>
			<cfset arrayAppend(result.errors, "El email es obligatorio")>
		<cfelseif NOT REFind("^[^@\s]+@[^@\s]+\.[^@\s]+$", arguments.userData.email)>
			<cfset result.isValid = false>
			<cfset arrayAppend(result.errors, "Formato de email inválido")>
		</cfif>

		<cfreturn result>
	</cffunction>
</cfcomponent>