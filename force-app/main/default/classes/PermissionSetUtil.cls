public class PermissionSetUtil {
    
    public static Boolean userHasPermissionSet(String permSetName) {
        return [SELECT Id FROM PermissionSetAssignment
                WHERE AssigneeId = :UserInfo.getUserId()
                  AND PermissionSet.Name = :permSetName
                LIMIT 1].size() > 0;
    }
}