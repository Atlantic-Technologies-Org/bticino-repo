/**
 * Created by lsenesi on 10/10/2019.
 */

public class UtentePortaleHandler {


    public static void disablePortalUser(Map<Id, Z_PortalUser__c> newPortalUserMap, Map<Id, Z_PortalUser__c> oldPortalUserMap){
        List<Id> contactIds = new List<Id>();
        List<Id> leadIds = new List<Id>();
        for (Z_PortalUser__c zPortalUser : newPortalUserMap.values()) {
            if (zPortalUser.Z_isEnabled__c == false && oldPortalUserMap.get(zPortalUser.Id).Z_isEnabled__c != zPortalUser.Z_isEnabled__c) {
                if (zPortalUser.Z_Contatto__c != null) {
                    contactIds.add(zPortalUser.Z_Contatto__c);
                }
                if (zPortalUser.Z_Lead__c != null) {
                    leadIds.add(zPortalUser.Z_Lead__c);
                }
            }
        }

        List<Contact> contactToUpdate = [SELECT Id, Z_DaCancellare__c, Z_UtentePortale__c FROM Contact WHERE Id IN :contactIds];
        List<Lead> leadToUpdate = [SELECT Id, Z_DaCancellare__c, Z_UtentePortale__c FROM Lead WHERE Id IN :leadIds];

        for (Contact tmpContact : contactToUpdate) {
            tmpContact.Z_DaCancellare__c = true;
            tmpContact.Z_UtentePortale__c = false;
        }

        for (Lead tmpLead : leadToUpdate) {
            tmpLead.Z_DaCancellare__c = true;
            tmpLead.Z_UtentePortale__c = false;
        }

        update contactToUpdate;
        update leadToUpdate;
    }
}