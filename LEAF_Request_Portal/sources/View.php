<?php
/*
 * As a work of the United States government, this project is in the public domain within the United States.
 */

/*
    Views for forms
    Date Created: September 25, 2008

*/

namespace Portal;

use App\Leaf\Db;

class View
{
    private const HISTORY_TYPE_ALL = 'all';
    private const HISTORY_TYPE_WORKFLOW = 'workflow';
    private const HISTORY_TYPE_NOTES = 'notes';
    private const HISTORY_TYPE_EMAIL = 'email';

    /**
     *
     * @var Db
     */
    private $db;

    /**
     *
     * @var \Login
     */
    private $login;

    /**
     *
     * @param Db $db
     * @param \Login $login
     *
     * Created at: 10/14/2022, 8:25:14 AM (America/New_York)
     */
    public function __construct(Db $db, Login $login)
    {
        $this->db = $db;
        $this->login = $login;
    }

    /**
     *
     * @param int $recordID
     *
     * @return array
     *
     * Created at: 10/13/2022, 12:21:13 PM (America/New_York)
     */
    public function buildViewStatus(int $recordID): array
    {
        // check privileges
        $form = new Form($this->db, $this->login);

        if (!$form->hasReadAccess($recordID)) {
            $return_value = array();
        } else {
            $result = array();
            $dir = new VAMC_Directory;

            $vars = array(':recordID' => $recordID);
            $sql1 = 'SELECT 1 as rowOrder, time, description, actionText, stepTitle,
                        dependencyID, comment, userID, userMetadata
                     FROM action_history
                     LEFT JOIN dependencies USING (dependencyID)
                     LEFT JOIN workflow_steps USING (stepID)
                     LEFT JOIN actions USING (actionType)
                     WHERE recordID=:recordID
                     UNION
                     SELECT 1 as rowOrder, timestamp, "Note Added", "N/A", "N/A",
                        "N/A", note, userID, userMetadata
                     FROM notes
                     WHERE recordID = :recordID
                     AND deleted IS NULL
                     UNION
                     SELECT 2 as rowOrder, `timestamp`, "Email Sent", "N/A", "N/A",
                        "N/A", concat(`recipients`, "<br />", `subject`), "", ""
                     FROM `email_tracker`
                     WHERE recordID = :recordID
                     ORDER BY time, rowOrder ASC';

            $res = $this->db->prepared_query($sql1, $vars);

            foreach ($res as $tmp)
            {
                $packet = [];
                $packet['time'] = $tmp['time'];

                if (strtolower($tmp['description']) == 'note added') {
                    $packet['description'] = 'Note Added: ';
                } elseif (strtolower($tmp['description']) == 'email sent') {
                    $packet['description'] = 'Email Sent: ';
                } elseif (empty($tmp['description']) && empty($tmp['actionText'])) {
                    $packet['description'] = 'Action';
                } elseif(!empty($tmp['stepTitle']) && $tmp['dependencyID'] < 0) {
                    $packet['description'] = $tmp['stepTitle'] . ': ' . $tmp['actionText'];
                } else {
                    $desc = empty($tmp['description']) ? 'Action' : $tmp['description'];
                    $packet['description'] = $desc . ': ' . $tmp['actionText'];
                }

                $packet['comment'] = $tmp['comment'];

                if (!empty($tmp['userID'])) {
                    $name = $tmp['userID'];
                    if(isset($tmp['userMetadata'])) {
                        $umd = json_decode($tmp['userMetadata'], true);
                        $display =  trim($umd['firstName'] . " " . $umd['lastName']);
                        $name = !empty($display) ? $display : $name;
                    }
                    $packet['userName'] = $name;
                }

                $result[] = $packet;
            }

            $sql2 = 'SELECT signature, userID, timestamp, stepTitle
                     FROM signatures
                     LEFT JOIN workflow_steps USING (stepID)
                     WHERE recordID=:recordID';

            $res = $this->db->prepared_query($sql2, $vars);

            foreach ($res as $tmp) {
                $packet = [];
                $packet['time'] = $tmp['timestamp'];
                $packet['description'] = $tmp['stepTitle'] . ': Digitally Signed';
                $packet['comment'] = 'Signature Hash: ' . $tmp['signature'];

                if (!empty($tmp['userID'])) {
                    $user = $dir->lookupLogin($tmp['userID']);
                    $name = isset($user[0]) ? "{$user[0]['Fname']} {$user[0]['Lname']}" : $tmp['userID'];
                    $packet['userName'] = $name;
                }

                $result[] = $packet;
            }

            usort($result, [self::class, 'sortArray']);

            $return_value = $result;
        }

        return $return_value;

    }

    public function getRecordHistoryPage(int $recordID, string $type = self::HISTORY_TYPE_ALL, int $page = 1, int $pageSize = 6): array
    {
        $type = $this->normalizeHistoryType($type);
        $page = max(1, $page);
        $pageSize = max(1, min(50, $pageSize));

        $form = new Form($this->db, $this->login);
        if (!$form->hasReadAccess($recordID)) {
            return [
                'type' => $type,
                'page' => $page,
                'pageSize' => $pageSize,
                'hasNext' => false,
                'hasPrev' => $page > 1,
                'items' => [],
            ];
        }

        $offset = ($page - 1) * $pageSize;
        $rows = $this->getRecordHistoryRows($recordID, $type, $pageSize + 1, $offset);
        $hasNext = count($rows) > $pageSize;

        if ($hasNext) {
            array_pop($rows);
        }

        return [
            'type' => $type,
            'page' => $page,
            'pageSize' => $pageSize,
            'hasNext' => $hasNext,
            'hasPrev' => $page > 1,
            'items' => $this->formatRecordHistoryRows($rows),
        ];
    }

    private function normalizeHistoryType(string $type): string
    {
        $type = strtolower(trim($type));

        return match ($type) {
            self::HISTORY_TYPE_WORKFLOW, self::HISTORY_TYPE_NOTES, self::HISTORY_TYPE_EMAIL => $type,
            default => self::HISTORY_TYPE_ALL,
        };
    }

    private function getRecordHistoryRows(int $recordID, string $type, int $limit, int $offset): array
    {
        $limit = max(1, $limit);
        $offset = max(0, $offset);
        $vars = [':recordID' => $recordID];

        $sql = match ($type) {
            self::HISTORY_TYPE_WORKFLOW => $this->buildWorkflowHistorySQL($limit, $offset),
            self::HISTORY_TYPE_NOTES => $this->buildNotesHistorySQL($limit, $offset),
            self::HISTORY_TYPE_EMAIL => $this->buildEmailHistorySQL($limit, $offset),
            default => $this->buildAllHistorySQL($limit, $offset),
        };

        return $this->db->prepared_query($sql, $vars);
    }

    private function buildWorkflowHistorySQL(int $limit, int $offset): string
    {
        return sprintf(
            "SELECT *
            FROM (
                SELECT
                    'opened' AS sourceType,
                    r.date AS timestamp,
                    0 AS sortOrder,
                    r.userID,
                    r.userMetadata,
                    NULL AS dependencyID,
                    NULL AS description,
                    NULL AS actionText,
                    NULL AS stepTitle,
                    NULL AS comment,
                    NULL AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    NULL AS signature
                FROM records r
                WHERE r.recordID = :recordID

                UNION ALL

                SELECT
                    'action' AS sourceType,
                    ah.time AS timestamp,
                    10 AS sortOrder,
                    ah.userID,
                    ah.userMetadata,
                    ah.dependencyID,
                    d.description,
                    a.actionText,
                    ws.stepTitle,
                    ah.comment,
                    NULL AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    NULL AS signature
                FROM action_history ah
                LEFT JOIN dependencies d USING (dependencyID)
                LEFT JOIN workflow_steps ws USING (stepID)
                LEFT JOIN actions a USING (actionType)
                WHERE ah.recordID = :recordID

                UNION ALL

                SELECT
                    'signature' AS sourceType,
                    s.timestamp AS timestamp,
                    30 AS sortOrder,
                    s.userID,
                    NULL AS userMetadata,
                    NULL AS dependencyID,
                    NULL AS description,
                    NULL AS actionText,
                    ws.stepTitle,
                    NULL AS comment,
                    NULL AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    s.signature
                FROM signatures s
                LEFT JOIN workflow_steps ws USING (stepID)
                WHERE s.recordID = :recordID
            ) history
            ORDER BY timestamp ASC, sortOrder ASC
            LIMIT %d OFFSET %d",
            $limit,
            $offset
        );
    }

    private function buildNotesHistorySQL(int $limit, int $offset): string
    {
        return sprintf(
            "SELECT
                'note' AS sourceType,
                n.timestamp AS timestamp,
                20 AS sortOrder,
                n.userID,
                NULL AS userMetadata,
                NULL AS dependencyID,
                NULL AS description,
                NULL AS actionText,
                NULL AS stepTitle,
                NULL AS comment,
                n.note AS note,
                NULL AS recipients,
                NULL AS subject,
                NULL AS signature
            FROM notes n
            WHERE n.recordID = :recordID
                AND n.deleted IS NULL
            ORDER BY timestamp ASC, sortOrder ASC
            LIMIT %d OFFSET %d",
            $limit,
            $offset
        );
    }

    private function buildEmailHistorySQL(int $limit, int $offset): string
    {
        return sprintf(
            "SELECT
                'email' AS sourceType,
                et.timestamp AS timestamp,
                40 AS sortOrder,
                et.userID,
                NULL AS userMetadata,
                NULL AS dependencyID,
                NULL AS description,
                NULL AS actionText,
                NULL AS stepTitle,
                NULL AS comment,
                NULL AS note,
                et.recipients,
                et.subject,
                NULL AS signature
            FROM email_tracker et
            WHERE et.recordID = :recordID
            ORDER BY timestamp ASC, sortOrder ASC
            LIMIT %d OFFSET %d",
            $limit,
            $offset
        );
    }

    private function buildAllHistorySQL(int $limit, int $offset): string
    {
        return sprintf(
            "SELECT *
            FROM (
                SELECT
                    'opened' AS sourceType,
                    r.date AS timestamp,
                    0 AS sortOrder,
                    r.userID,
                    r.userMetadata,
                    NULL AS dependencyID,
                    NULL AS description,
                    NULL AS actionText,
                    NULL AS stepTitle,
                    NULL AS comment,
                    NULL AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    NULL AS signature
                FROM records r
                WHERE r.recordID = :recordID

                UNION ALL

                SELECT
                    'action' AS sourceType,
                    ah.time AS timestamp,
                    10 AS sortOrder,
                    ah.userID,
                    ah.userMetadata,
                    ah.dependencyID,
                    d.description,
                    a.actionText,
                    ws.stepTitle,
                    ah.comment,
                    NULL AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    NULL AS signature
                FROM action_history ah
                LEFT JOIN dependencies d USING (dependencyID)
                LEFT JOIN workflow_steps ws USING (stepID)
                LEFT JOIN actions a USING (actionType)
                WHERE ah.recordID = :recordID

                UNION ALL

                SELECT
                    'note' AS sourceType,
                    n.timestamp AS timestamp,
                    20 AS sortOrder,
                    n.userID,
                    NULL AS userMetadata,
                    NULL AS dependencyID,
                    NULL AS description,
                    NULL AS actionText,
                    NULL AS stepTitle,
                    NULL AS comment,
                    n.note AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    NULL AS signature
                FROM notes n
                WHERE n.recordID = :recordID
                    AND n.deleted IS NULL

                UNION ALL

                SELECT
                    'signature' AS sourceType,
                    s.timestamp AS timestamp,
                    30 AS sortOrder,
                    s.userID,
                    NULL AS userMetadata,
                    NULL AS dependencyID,
                    NULL AS description,
                    NULL AS actionText,
                    ws.stepTitle,
                    NULL AS comment,
                    NULL AS note,
                    NULL AS recipients,
                    NULL AS subject,
                    s.signature
                FROM signatures s
                LEFT JOIN workflow_steps ws USING (stepID)
                WHERE s.recordID = :recordID

                UNION ALL

                SELECT
                    'email' AS sourceType,
                    et.timestamp AS timestamp,
                    40 AS sortOrder,
                    et.userID,
                    NULL AS userMetadata,
                    NULL AS dependencyID,
                    NULL AS description,
                    NULL AS actionText,
                    NULL AS stepTitle,
                    NULL AS comment,
                    NULL AS note,
                    et.recipients,
                    et.subject,
                    NULL AS signature
                FROM email_tracker et
                WHERE et.recordID = :recordID
            ) history
            ORDER BY timestamp ASC, sortOrder ASC
            LIMIT %d OFFSET %d",
            $limit,
            $offset
        );
    }

    private function formatRecordHistoryRows(array $rows): array
    {
        $dir = new VAMC_Directory;
        $nameCache = [];
        $result = [];

        foreach ($rows as $row) {
            $entry = [
                'timestamp' => (int)$row['timestamp'],
                'historyType' => match ($row['sourceType']) {
                    'email' => self::HISTORY_TYPE_EMAIL,
                    'note' => self::HISTORY_TYPE_NOTES,
                    default => self::HISTORY_TYPE_WORKFLOW,
                },
                'userName' => $this->resolveHistoryUserName($row, $dir, $nameCache),
                'description' => '',
                'comment' => '',
            ];

            switch ($row['sourceType']) {
                case 'opened':
                    $entry['description'] = 'New Request Opened';
                    $entry['comment'] = '';
                    break;
                case 'action':
                    $entry['description'] = $this->formatActionDescription($row);
                    $entry['comment'] = $row['comment'] ?? '';
                    break;
                case 'note':
                    $entry['description'] = 'Note Added: ';
                    $entry['comment'] = $row['note'] ?? '';
                    break;
                case 'signature':
                    $entry['description'] = trim(($row['stepTitle'] ?? '') . ': Digitally Signed', ': ');
                    $entry['comment'] = 'Signature Hash: ' . ($row['signature'] ?? '');
                    break;
                case 'email':
                    $entry['description'] = 'Email Sent: ';
                    $entry['comment'] = trim(($row['recipients'] ?? '') . "\n" . ($row['subject'] ?? ''));
                    break;
            }

            $result[] = $entry;
        }

        return $result;
    }

    private function resolveHistoryUserName(array $row, VAMC_Directory $dir, array &$nameCache): string
    {
        $userID = $row['userID'] ?? '';
        if ($userID === null || trim($userID) === '') {
            return '';
        }

        if (!empty($row['userMetadata'])) {
            $userMetadata = json_decode($row['userMetadata'], true);
            if (is_array($userMetadata)) {
                $displayName = trim(($userMetadata['firstName'] ?? '') . ' ' . ($userMetadata['lastName'] ?? ''));
                if ($displayName !== '') {
                    return $displayName;
                }
            }
        }

        if (isset($nameCache[$userID])) {
            return $nameCache[$userID];
        }

        $user = $dir->lookupLogin($userID);
        $nameCache[$userID] = isset($user[0]) ? trim("{$user[0]['Fname']} {$user[0]['Lname']}") : $userID;

        return $nameCache[$userID];
    }

    private function formatActionDescription(array $row): string
    {
        $description = strtolower(trim((string)($row['description'] ?? '')));
        $actionText = trim((string)($row['actionText'] ?? ''));
        $stepTitle = trim((string)($row['stepTitle'] ?? ''));
        $dependencyID = isset($row['dependencyID']) ? (int)$row['dependencyID'] : 0;

        if ($description === 'note added') {
            return 'Note Added: ';
        }

        if ($description === 'email sent') {
            return 'Email Sent: ';
        }

        if ($description === '' && $actionText === '') {
            return 'Action';
        }

        if ($stepTitle !== '' && $dependencyID < 0) {
            return $stepTitle . ': ' . $actionText;
        }

        $desc = trim((string)($row['description'] ?? ''));
        if ($desc === '') {
            $desc = 'Action';
        }

        return $desc . ': ' . $actionText;
    }

    /**
     *
     * @param string $userID
     *
     * @return array
     *
     * Created at: 10/14/2022, 8:25:46 AM (America/New_York)
     */
    public function buildViewBookmarks(string $userID): array
    {
        $var = array(':bookmarkID' => 'bookmark_' . $userID);
        $sql =
           'SELECT tags.recordID, stepBgColor, stepFontColor, actionIcon, stepTitle,
                actionTextPasttense, title, submitted, lastStatus
            FROM tags
            LEFT JOIN records USING (recordID)
            LEFT JOIN (
                SELECT recordID, actionType, dependencyID
                FROM action_history
                ORDER BY actionID DESC) lj1 USING (recordID)
            LEFT JOIN actions USING (actionType)
            LEFT JOIN step_dependencies USING (dependencyID)
            LEFT JOIN workflow_steps USING (stepID)
            WHERE tag = :bookmarkID
            GROUP BY recordID';

        $res = $this->db->prepared_query($sql, $var);

        return (array) $res;
    }

    /**
     *
     * @param array $a
     * @param array $b
     *
     * @return int
     *
     * Created at: 10/14/2022, 8:41:59 AM (America/New_York)
     */
    private static function sortArray(array $a, array $b): int
    {
        return $a['time'] - $b['time'];
    }
}
