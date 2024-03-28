global class WebService_UserTerritory {
    
    webservice static void doRoolBack(List<Id> account_ids, ID owner_id ) {
        try { 
            List<Account> list_account = [select Id, OwnerId from Account where id in :account_ids for update];
            for(Account a : list_account) a.OwnerId =  owner_id;
            
            List<Contact> list_contact =  [select id, OwnerId from Contact where AccountId in :account_ids for update];
            for(Contact c : list_contact) c.OwnerId = owner_id;
            
        WFCAFGUtilities.stop = true;
            update list_contact;
            update list_account;
        } catch (Exception e) {
            // TODO
        }
    }
}