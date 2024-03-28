@isTest
private class Test_User {

    static testMethod void testTrigger_User() {
    
        /* Test TRIGGER:
         * User_BI_BU_Verifica_Associazione_Auto_Profilo
         *
         * CONDIZIONI:
         * Modificando il profilo utente di chi esegue il trigger (DSI) verifica che il campo auto di riferimento sia adeguato
         */
        //AlbertoF:04.01.2012
        User currUser = [Select Name,Z_Tipo_Auto__c,Z_Auto_Riferimento__c,Z_FasciaKm__c,                                                        
                        Z_Var_Tipo_Auto__c, Z_Var_Auto_Riferimento__c,                                                         
                        Z_Var_FasciaKm__c, Z_Dt_Var_FasciaKm__c,
                        UserRoleId                                                   
                        from User                                                   
                        where Id = :UserInfo.getUserId()];
        
        currUser.Z_Dt_Var_FasciaKm__c = Date.Today();
        update currUser;
        
        UserRole ur = [Select Id from UserRole where Name like 'RV%-%' limit 1]; 
        currUser.UserRoleId = ur.Id;
        try {
            update currUser;
        } catch (Exception e) {
        }

        UserRole urc = [Select Id from UserRole where Name like 'COO-%' limit 1]; 
        currUser.UserRoleId = urc.Id;
        try {
            update currUser;
        } catch (Exception e) {
        }

        UserRole urf = [Select Id from UserRole where Name like 'FTC-%' limit 1]; 
        currUser.UserRoleId = urf.Id;
        try {
            update currUser;
        } catch (Exception e) {
        }

    }
    
}