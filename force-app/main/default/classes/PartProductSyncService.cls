public with sharing class PartProductSyncService {

    public static void syncPartsWithProducts() {
        if (!isUserAuthorized()) {
            throw new AuraHandledException('User does not have permission to execute this process');
        }

        List<SQX_Part__c> partsToProcess = [
            SELECT Id, Name, Part_Number__c
            FROM SQX_Part__c
            WHERE Active__c = true AND Product__c = null
        ];
        if (partsToProcess.isEmpty()) {
            return;
        }

        Set<String> partNumbers = new Set<String>();
        for (SQX_Part__c part : partsToProcess) {
            if (String.isNotBlank(part.Part_Number__c)) {
                partNumbers.add(part.Part_Number__c);
            }
        }
        if (partNumbers.isEmpty()) return;

        Map<String, Product2> productMap = new Map<String, Product2>();
        for (Product2 p : [
            SELECT Id, Name, ProductCode, IsActive 
            FROM Product2
            WHERE ProductCode IN :partNumbers AND IsActive = true
        ]) {
            productMap.put(p.ProductCode, p);
        }

        List<Product2> productsToInsert = new List<Product2>();
        List<SQX_Part__c> partsToUpdate = new List<SQX_Part__c>();

        for (SQX_Part__c part : partsToProcess) {
            Product2 matchedProduct = productMap.get(part.Part_Number__c);
            if (matchedProduct == null) {
                productsToInsert.add(new Product2(
                    Name = part.Name,
                    ProductCode = part.Part_Number__c,
                    IsActive = true
                ));
            }
        }

        if (!productsToInsert.isEmpty()) {
            insert productsToInsert;
            for (Product2 p : productsToInsert) {
                productMap.put(p.ProductCode, p);
            }
        }

        for (SQX_Part__c part : partsToProcess) {
            Product2 matchedProduct = productMap.get(part.Part_Number__c);
            if (matchedProduct != null) {
                part.Product__c = matchedProduct.Id;
                partsToUpdate.add(part);
            }
        }

        if (!partsToUpdate.isEmpty()) {
            update partsToUpdate;
        }
    }

    private static Boolean isUserAuthorized() {
        Profile userProfile = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        Boolean isSysAdmin = (userProfile.Name == 'System Administrator');
        Boolean hasCQPerm = PermissionSetUtil.userHasPermissionSet('CQ_Product_Admin');
        return isSysAdmin && hasCQPerm;
    }
}