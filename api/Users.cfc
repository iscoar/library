component restpath = "/users"
rest = "true" {
	remote array
	function getUsers() restPath = ""
	httpMethod = "GET"
	produces = "application/json" {
		users = QueryExecute(("SELECT * FROM users"));
		return queryToArray(users);
	}

	remote struct
	function getUser(required numeric id restargsource = "path") restPath = "{id}"
	httpMethod = "GET"
	produces = "application/json" {
		user = QueryExecute("SELECT * FROM users WHERE id = :ID", {
			ID = {cfsqltype = "cf_sql_integer", value = id}
		});

		if (user.recordCount == 0) {
			restSetResponse({
				status: 404,
				content: {
					"error": "Usuario no encontrado"
				}
			});
			return structNew();
		}
		return queryRowToStruct(user, 1);
	}

	remote struct
	function createUser(required struct body restargsource = "body") restPath = ""
	httpMethod = "POST"
	produces = "application/json"
	consumes = "application/json" {
		var validation = validateUserStruct(arguments.body);
		if (!validation.isValid) {
			restSetResponse({
				status:400,
				content: {
					"errors": validation.errors
				}
			});
			return structNew();
		}

		queryExecute("INSERT INTO users (name, email) VALUES (:name, :email)", {
			name = { cfsqltype = "cf_sql_varchar", value = arguments.body.name },
			email = { cfsqltype = "cf_sql_varchar", value = arguments.body.email }
		});

		var newUser = {
			"name" = arguments.body.name,
			"email" = arguments.body.email
		}

		restSetResponse({
			status: 201,
			content: newUser
		});
		return structNew();
	}

	remote struct
	function updateUser(required numeric id restargsource = "Path", required struct body restargsource = "body") restPath = "{id}"
	httpMethod = "PUT"
	produces = "application/json"
	consumes = "application/json" {
		var exists = validateUserExists(arguments.id);
		if(!exists) {
			restSetResponse({
				status: 404,
				content: {
					"error": "Usuario no encontrado"
				}
			});
			return structNew();
		}

		var validation = validateUserStruct(arguments.body);
		if ( !validation.isValid ) {
			restSetResponse({
				status:400,
				content: {
					"errors": validation.errors
				}
			});
			return structNew();
		}

		queryExecute("UPDATE users SET name = :name, email = :email WHERE id = :id", {
			name = { cfsqltype = "cf_sql_varchar", value = arguments.body.name },
			email = { cfsqltype = "cf_sql_varchar", value = arguments.body.email },
			id = { cfsqltype = "cf_sql_integer", value = arguments.id }
		});

		var updatedUser = {
			"id" = arguments.id,
			"name" = arguments.body.name,
			"email" = arguments.body.email
		}

		restSetResponse({
			status: 200,
			content: updatedUser
		});
		return structNew();
	}

	remote struct
	function deleteUser(required numeric id restargsource = "Path") restPath="{id}"
	httpMethod="DELETE"
	produces="application/json" {
		var exists = validateUserExists(arguments.id);
		if(!exists) {
			restSetResponse({
				status: 404,
				content: {
					"error": "Usuario no encontrado"
				}
			});
			return structNew();
		}

		queryExecute("DELETE FROM users WHERE id = :id", {
			id = { cfsqltype = "cf_sql_integer", value = arguments.id }
		});

		restSetResponse({
			status: 204,
			content: { "message": "Usuario Eliminado" }
		});
		return structNew();
	}

	private struct
	function queryRowToStruct(required query qry, required numeric row) {
		var result = {};
			for (col in arguments.qry.columnList) {
				result[lcase(col)] = arguments.qry[col][arguments.row];
		}
		return result;
	}

	private array
	function queryToArray(required query qry) {
		var result = [];
		for (i = 1; i <= arguments.qry.recordCount; i++) {
			arrayAppend(result, queryRowToStruct(arguments.qry, i));
		}
		return result;
	}

	private struct
	function validateUserStruct(required struct userData) {
		var result = {isValid=true, errors=[]};

		if ( !structKeyExists(arguments.userData, "name") || len(trim(arguments.userData.name)) == 0 ) {
			result.isValid = false;
			arrayAppend(result.errors, "El nombre es obligatorio");
		}

		if ( !structKeyExists(arguments.userData, "email") || len(trim(arguments.userData.email)) == 0 ) {
			result.isValid = false;
			arrayAppend(result.errors, "El email es obligatorio");
		} else if ( !REFind("^[^@\s]+@[^@\s]+\.[^@\s]+$", arguments.userData.email) ) {
			result.isValid = false;
			arrayAppend(result.errors, "Formato de email inválido");
		}
		return result;
	}

	private boolean
	function validateUserExists(required integer id) {
		checkUser = queryExecute("SELECT id FROM users WHERE id = :id", {
			id = { cfsqltype = "cf_sql_integer", value = id }
		});

		return !(checkUser.recordCount == 0);
	}
}