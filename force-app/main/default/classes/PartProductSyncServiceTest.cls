@isTest
public class PartProductSyncServiceTest {

static User adminUser;
static User standardUser;

@testSetup
static void setupData() {
    System.debug('*** setupData: START ***');

    Profile adminProfile = [SELECT Id, Name FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        adminUser = new User(
            Username = 'ta1@test.com',
            Alias = 'sadm',
            Email = 'ta1@test.com',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LastName = 'ta1'
        );
        insert adminUser;

        PermissionSet permSet = [SELECT Id, Name FROM PermissionSet WHERE Name = 'CQ_Product_Admin' LIMIT 1];

        System.runAs(adminUser) {
            insert new PermissionSetAssignment(
                AssigneeId = adminUser.Id,
                PermissionSetId = permSet.Id
            );
        }

    SQX_Part__c partActive = new SQX_Part__c(Name = 'PartActive', Part_Number__c = 'P100', Active__c = true);
    SQX_Part__c partInactive = new SQX_Part__c(Name = 'PartInactive', Part_Number__c = 'P200', Active__c = false);
    insert new List<SQX_Part__c>{ partActive, partInactive };
}

@isTest
static void testSync() {
    System.debug('*** testSync: START ***');

    User admin = [SELECT Id, Alias FROM User WHERE Alias = 'sadm' LIMIT 1];

    Test.startTest();
    System.runAs(admin) {
        PartProductSyncService.syncPartsWithProducts();
    }
    Test.stopTest();

    SQX_Part__c activePart = [
        SELECT Id, Name, Product__c
        FROM SQX_Part__c
        WHERE Name = 'PartActive'
        LIMIT 1

    SQX_Part__c inactivePart = [
        SELECT Id, Name, Product__c
        FROM SQX_Part__c
        WHERE Name = 'PartInactive'
        LIMIT 1
    ];
    System.assertEquals(null, inactivePart.Product__c, 'Inactive part should not be linked');

    Product2 prod = [
        SELECT Id, Name, ProductCode, IsActive
        FROM Product2
        WHERE ProductCode = 'P100'
        LIMIT 1
    ];

    System.debug('*** testSync: END ***');
}

}