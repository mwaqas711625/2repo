
<?php

session_start();

require_once __DIR__ . '/../../database/config.php';

// Database class ka object
$db = new Database();

$error = "";

// Check POST request
if ($_SERVER["REQUEST_METHOD"] === "POST") {

    $email = trim($_POST["email"] ?? "");
    $password = $_POST["password"] ?? "";

    if (empty($email) || empty($password)) {

        $error = "Please enter email and password.";

    } else {

        try {

            // Step 1: Find user by email
            $users = $db->select(
                "users",
                ["*"],
                ["email" => $email]
            );

            // Step 2: Check user exists
            if (!empty($users)) {

                $user = $users[0];

                // Step 3: Verify password
                if (
                    password_verify($password, $user["password"]) &&
                    $user["status"] === "active"
                ) {

                    // Step 4: Get user's role
                    $roles = $db->select(
                        "roles",
                        ["role_name"],
                        ["role_id" => $user["role_id"]]
                    );

                    if (!empty($roles)) {

                        $roleName = strtolower(
                            trim($roles[0]["role_name"])
                        );

                        // Step 5: Allow only Admin
                        if (
                            $roleName === "admin" ||
                            $roleName === "administrator"
                        ) {

                            // Regenerate session ID
                            session_regenerate_id(true);

                            // Store user information in session
                            $_SESSION["user_id"] = $user["user_id"];
                            $_SESSION["email"] = $user["email"];
                            $_SESSION["full_name"] = $user["full_name"];
                            $_SESSION["role"] = $roleName;

                            // Redirect to dashboard
                            header("Location: ../../dashboard.php");
                            exit;
                        } else {

                            $error = "You are not authorized as Admin.";

                        }

                    } else {

                        $error = "User role not found.";
                        echo "User role not found for role_id: " . htmlspecialchars($user["role_id"]);
        
                    }

                } else {

                    $error = "Invalid email or password.";
                    echo "Invalid login attempt for email: " . htmlspecialchars($email);   

                }

            } else {

                $error = "Invalid email or password.";

            }

        } catch (Exception $e) {

            $error = "Something went wrong. Please try again.";

            // Development ke waqt error log
            error_log($e->getMessage());

        }

    }

}
?>
