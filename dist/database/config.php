
<?php

class Database
{
    // =====================================
    // 1. DATABASE CONNECTION
    // =====================================

    private $host = "localhost";
    private $username = "root";
    private $password = "";
    private $database = "hospital_db";

    public $conn;

    public function __construct()
    {
        $this->conn = new mysqli(
            $this->host,
            $this->username,
            $this->password,
            $this->database
        );

        if ($this->conn->connect_error) {
            throw new Exception(
                "Connection Failed: " . $this->conn->connect_error
            );
        }

        $this->conn->set_charset("utf8mb4");
    }


    // =====================================
    // 2. VALIDATE TABLE AND COLUMN NAMES
    // =====================================

    private function validName($name)
    {
        if (!preg_match('/^[a-zA-Z_][a-zA-Z0-9_]*$/', $name)) {
            throw new Exception("Invalid table or column name");
        }

        return "`" . $name . "`";
    }


    // =====================================
    // 3. BIND PARAMETERS
    // =====================================

    private function bindValues($stmt, $values)
    {
        if (empty($values)) {
            return;
        }

        $types = str_repeat("s", count($values));

        $params = [$types];

        foreach ($values as $key => $value) {
            $params[] = &$values[$key];
        }

        call_user_func_array(
            [$stmt, "bind_param"],
            $params
        );
    }


    // =====================================
    // 4. BUILD WHERE CONDITION
    // =====================================

    private function buildWhere($where)
    {
        if (empty($where)) {
            return ["", []];
        }

        $conditions = [];
        $values = [];

        foreach ($where as $column => $value) {

            $conditions[] = $this->validName($column) . " = ?";
            $values[] = $value;

        }

        $sql = " WHERE " . implode(" AND ", $conditions);

        return [$sql, $values];
    }


    // =====================================
    // 5. INSERT METHOD
    // =====================================

    public function insert($table, $data)
    {
        if (empty($data)) {
            throw new Exception("Insert data cannot be empty");
        }

        $table = $this->validName($table);

        $columns = [];
        $placeholders = [];

        foreach ($data as $column => $value) {
            $columns[] = $this->validName($column);
            $placeholders[] = "?";
        }

        $columnNames = implode(", ", $columns);
        $values = array_values($data);

        $placeholderList = implode(", ", $placeholders);

        $sql = "INSERT INTO $table
                ($columnNames)
                VALUES ($placeholderList)";

        $stmt = $this->conn->prepare($sql);

        $this->bindValues($stmt, $values);

        if (!$stmt->execute()) {
            throw new Exception($stmt->error);
        }

        $insertId = $this->conn->insert_id;

        $stmt->close();

        return $insertId;
    }


    // =====================================
    // 6. UPDATE METHOD
    // =====================================

    public function update($table, $data, $where)
    {
        if (empty($data) || empty($where)) {
            throw new Exception(
                "Update data and WHERE condition are required"
            );
        }

        $table = $this->validName($table);

        $set = [];

        foreach ($data as $column => $value) {
            $set[] = $this->validName($column) . " = ?";
        }

        $setSQL = implode(", ", $set);

        list($whereSQL, $whereValues) = $this->buildWhere($where);

        $sql = "UPDATE $table SET $setSQL $whereSQL";

        $values = array_merge(
            array_values($data),
            $whereValues
        );

        $stmt = $this->conn->prepare($sql);

        $this->bindValues($stmt, $values);

        if (!$stmt->execute()) {
            throw new Exception($stmt->error);
        }

        $affectedRows = $stmt->affected_rows;

        $stmt->close();

        return $affectedRows;
    }


    // =====================================
    // 7. DELETE METHOD
    // =====================================

    public function delete($table, $where)
    {
        if (empty($where)) {
            throw new Exception(
                "WHERE condition is required for deletion"
            );
        }

        $table = $this->validName($table);

        list($whereSQL, $values) = $this->buildWhere($where);

        $sql = "DELETE FROM $table $whereSQL";

        $stmt = $this->conn->prepare($sql);

        $this->bindValues($stmt, $values);

        if (!$stmt->execute()) {
            throw new Exception($stmt->error);
        }

        $affectedRows = $stmt->affected_rows;

        $stmt->close();

        return $affectedRows;
    }


    // =====================================
    // 8. SELECT METHOD
    // =====================================

    public function select(
        $table,
        $columns = ["*"],
        $where = [],
        $orderBy = null,
        $direction = "ASC",
        $limit = null,
        $offset = 0
    ) {

        $table = $this->validName($table);

        if (!is_array($columns) || empty($columns)) {
            throw new Exception("Invalid columns");
        }

        $selectedColumns = [];

        foreach ($columns as $column) {

            if ($column === "*") {
                $selectedColumns[] = "*";
            } else {
                $selectedColumns[] = $this->validName($column);
            }

        }

        $columnSQL = implode(", ", $selectedColumns);

        list($whereSQL, $values) = $this->buildWhere($where);

        $sql = "SELECT $columnSQL FROM $table $whereSQL";

        if ($orderBy !== null) {

            $orderBy = $this->validName($orderBy);

            $direction = strtoupper($direction);

            if (!in_array($direction, ["ASC", "DESC"], true)) {
                throw new Exception("Invalid sort direction");
            }

            $sql .= " ORDER BY $orderBy $direction";
        }

        if ($limit !== null) {

            $limit = (int) $limit;
            $offset = (int) $offset;

            if ($limit < 1 || $offset < 0) {
                throw new Exception("Invalid limit or offset");
            }

            $sql .= " LIMIT ? OFFSET ?";

            $values[] = $limit;
            $values[] = $offset;
        }

        $stmt = $this->conn->prepare($sql);

        $this->bindValues($stmt, $values);

        if (!$stmt->execute()) {
            throw new Exception($stmt->error);
        }

        $result = $stmt->get_result();

        $rows = $result->fetch_all(MYSQLI_ASSOC);

        $stmt->close();

        return $rows;
    }


    // =====================================
    // 9. PAGINATION METHOD
    // =====================================

    public function paginate(
        $table,
        $page = 1,
        $perPage = 10,
        $where = [],
        $orderBy = null,
        $direction = "ASC"
    ) {

        $table = $this->validName($table);

        $page = max(1, (int) $page);
        $perPage = max(1, min(100, (int) $perPage));

        $offset = ($page - 1) * $perPage;

        list($whereSQL, $values) = $this->buildWhere($where);

        // Count total records

        $countSQL = "SELECT COUNT(*) AS total
                     FROM $table $whereSQL";

        $countStmt = $this->conn->prepare($countSQL);

        $this->bindValues($countStmt, $values);

        $countStmt->execute();

        $countResult = $countStmt->get_result();

        $totalRecords = (int) $countResult->fetch_assoc()["total"];

        $countStmt->close();

        // Calculate total pages

        $totalPages = (int) ceil($totalRecords / $perPage);

        // Fetch current page records

        $records = $this->select(
            $table,
            ["*"],
            $where,
            $orderBy,
            $direction,
            $perPage,
            $offset
        );

        return [
            "data" => $records,
            "total_records" => $totalRecords,
            "per_page" => $perPage,
            "current_page" => $page,
            "total_pages" => $totalPages
        ];
    }


    // =====================================
    // 10. CLOSE DATABASE CONNECTION
    // =====================================

    public function __destruct()
    {
        if ($this->conn instanceof mysqli) {
            $this->conn->close();
        }
    }

}

?>
