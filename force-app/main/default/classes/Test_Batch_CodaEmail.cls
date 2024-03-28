@isTest
private class Test_Batch_CodaEmail {
    
    private static testMethod void myUnitTest() {
		
        //Creazione nuovo utente
        User us1 = TestMethod_Data.createUser();
        us1.profileId = UserInfo.getProfileId();
        
        system.runAs(us1)
        {
            List<EmailTemplate> emails = new List<EmailTemplate>();
            for (Integer i=0;i<=7;i++) {
                EmailTemplate e = New EmailTemplate();
                e.FolderId = UserInfo.getUserId();
                e.Name = 'Conferma Registrazione Utente - Contatto'+i;
                e.DeveloperName = 'IAM_Test_'+i;
                e.TemplateType = 'visualforce';
                e.Subject = 'TEST_IAM';
                e.Body = 'Confermare la registrazione dell\'utente cliccando sul link ...';
                e.Markup = '<messaging:emailTemplate subject="Conferma Registrazione" recipientType="Contact" relatedToType="Z_PortalUser__c" language="IT"> <messaging:plainTextEmailBody > Body </messaging:plainTextEmailBody> </messaging:emailTemplate>';
                emails.add(e);
            }
            insert emails;
        }
        
        
        //Creazione nuovo utente
        User us2 = TestMethod_Data.createUser();
        us2.profileId = UserInfo.getProfileId();
        Utility__c utCS = new Utility__c();
        
        system.runAs(us2)
        {
            utCs.IAM_CATEGORIA_PRIVATI__c = Cost.CAT_CFI;	// 13/01/2016 -	Rotatori - Aggiunta Costante in Cost.cls
            utCs.Z_TemplNewUserLead__c = 'IAM_Test_0';
            utCs.Z_TemplNewUserContact__c = 'IAM_Test_1';
            utCs.Z_TemplDelUserLead__c = 'IAM_Test_2';
            utCs.Z_TemplDelUserContact__c = 'IAM_Test_3';
            utCs.Z_TemplNewEmailLead__c = 'IAM_Test_4';
            utCs.Z_TemplNewEmailContact__c = 'IAM_Test_5';
            utCS.Z_TemplNewPwdLead__c = 'IAM_Test_6';
            utCS.Z_TemplNewPwdContact__c = 'IAM_Test_7';
            insert utCs;
    	}
        
        //Creazione nuovo utente
        User us = TestMethod_Data.createUser();
        us.profileId = UserInfo.getProfileId();
        
        Z_CAP__c cap;
        Z_Nazione__c nazione;
         
        system.runAs(us){
        
            //Creo il cap, la nazione e il codice oggetto per l'entità account
            cap = TestMethod_Data.createCAP();
            insert cap;
            
            nazione = TestMethod_data.createNazione();
            insert nazione;
            
            Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
            insert codOgg;
            
            Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
            insert codServCS;
            
            TestMethod_Data.createCampaignCustomSetting();
        }
               
        //Creazione account
        Account acc = TestMethod_Data.createAccount();
        //acc.Z_Macrocategoria_BT__c = utCs.IAM_CATEGORIA_PRIVATI__c;
        // 13/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc.Z_MacroCat__c	=	utCs.IAM_CATEGORIA_PRIVATI__c;
        
        insert acc;
        
        WFCAFGUtilities.stop = false;

        Contact c = TestMethod_Data.createContact();
        c.AccountId = acc.Id;
        c.Z_MacroCat__c	=	acc.Z_MacroCat__c;	//29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
        c.FirstName = 'Nora';
        c.LastName = 'Zoe';
        c.Email = 'iamnew2121@atlantic.it';
        c.Z_FirstNameNorm__c = Normalization.NormalizeName('Nora');
        c.Z_LastNameNorm__c = Normalization.NormalizeName('Zoe');
        
        Lead l = TestMethod_Data.creaLead();
        l.FirstName = 'Nora';
        l.LastName = 'Zoe';
        l.Email = 'iamnew2121@atlantic.it';
        l.Z_Nome_Normalizzato__c = Normalization.NormalizeName('Nora');
        l.Z_Cognome_Normalizzato__c = Normalization.NormalizeName('Zoe'); 
        insert c;
        WFCAFGUtilities.stop = false;
        insert l;   
        WFCAFGUtilities.stop = false;
        
        List<Z_CodaMail__c> listCM = new List<Z_CodaMail__c>();
        Z_CodaMail__c test_1 = new  Z_CodaMail__c();
        test_1.Z_DaSpedire__c = true;
        test_1.Z_Inviata__c = false;
        test_1.Z_TipoMail__c = 'reg';
        test_1.Z_Lead__c = l.id;
        listCM.add(test_1);
        Z_CodaMail__c test_2 = new  Z_CodaMail__c();
        test_2.Z_DaSpedire__c = true;
        test_2.Z_Inviata__c = false;
        test_2.Z_TipoMail__c = 'reg';
        test_2.Z_Contact__c = c.id;
        listCM.add(test_2);
        Z_CodaMail__c test_3 = new  Z_CodaMail__c();
        test_3.Z_DaSpedire__c = true;
        test_3.Z_Inviata__c = false;
        test_3.Z_TipoMail__c = 'forgot';
        test_3.Z_Contact__c = c.id;
        listCM.add(test_3);
        Z_CodaMail__c test_4 = new  Z_CodaMail__c();
        test_4.Z_DaSpedire__c = true;
        test_4.Z_Inviata__c = false;
        test_4.Z_TipoMail__c = 'forgot';
        test_4.Z_Lead__c = l.id;
        listCM.add(test_4);
        Z_CodaMail__c test_5 = new  Z_CodaMail__c();
        test_5.Z_DaSpedire__c = true;
        test_5.Z_Inviata__c = false;
        test_5.Z_TipoMail__c = 'delete';
        test_5.Z_Lead__c = l.id;
        listCM.add(test_5);
        Z_CodaMail__c test_6 = new  Z_CodaMail__c();
        test_6.Z_DaSpedire__c = true;
        test_6.Z_Inviata__c = false;
        test_6.Z_TipoMail__c = 'delete';
        test_6.Z_Contact__c = c.id;
        listCM.add(test_6);
        Z_CodaMail__c test_7 = new  Z_CodaMail__c();
        test_7.Z_DaSpedire__c = true;
        test_7.Z_Inviata__c = false;
        test_7.Z_TipoMail__c = 'newemail';
        test_7.Z_Contact__c = c.id;
        listCM.add(test_7);
        Z_CodaMail__c test_8 = new  Z_CodaMail__c();
        test_8.Z_DaSpedire__c = true;
        test_8.Z_Inviata__c = false;
        test_8.Z_TipoMail__c = 'newemail';
        test_8.Z_Contact__c = c.id;
        listCM.add(test_8);
        insert listCM;
        Test.startTest();
        Batch_CodaEmail batchObj = new Batch_CodaEmail();
        Database.BatchableContext bc;
        batchObj.execute(bc, listCM);
        Test.stopTest();
        
    }
    

}