/**
 * Created by ftrapani on 16/12/2019.
 */
@isTest
public with sharing class Test_CreaDocumentoWEA {

    @testSetup
    static void dataCreator(){

        List<Account> accToInsert = new List<Account>();

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();

        acc.Name = 'Acc dataCreator';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456f';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'GENOVA';
        acc.BillingPostalCode = '21110';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21110';
        acc.Z_Localita_sede_legale__c = 'GENOVA';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c ='M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-00';
        accToInsert.add(acc);

        Account acc2 = new Account();
        acc2.Name = 'Acc dataCreatorNoOtherData';
        acc2.Z_Partita_IVA__c = '10991860145';
        acc2.Z_Codice_Fiscale__c = 'erttre54e45e456f';
        acc2.BillingStreet = 'VIA tal dei tali 27';
        acc2.BillingCity = 'Milano';
        acc2.BillingPostalCode = '21110';
        acc2.BillingState = 'MI';
        acc2.BillingCountry = 'IT';
        acc2.Z_CAP_Sede_Legale__c = '21110';
        acc2.Z_Localita_sede_legale__c = 'Milano';
        acc2.Z_Provincia_sede_legale__c = 'MI';
        acc2.BillingCountry = 'IT';
        acc2.Z_Descrizione_Nazione__c = nazione.Id;
        acc2.Z_Macrocategoria__c='GG';
        acc2.Z_Da_Prospect__c = true;
        acc2.Z_Codice_Servizi__c = 'Tests';
        acc2.Z_MacroArea__c ='M1';
        acc2.Z_MacroCat__c = 'GG';
        acc2.Z_Stato_Fatt__c=false;
        acc2.Z_IdCliente__c='9999-01';
        accToInsert.add(acc2);

        Account acc3 = new Account();
        acc3.Name = 'Acc self';
        acc3.Z_Partita_IVA__c = '10912360145';
        acc3.Z_Codice_Fiscale__c = 'eerfre54e45e456f';
        acc3.BillingStreet = 'Via da qui 23';
        acc3.BillingCity = 'Milano';
        acc3.BillingPostalCode = '21110';
        acc3.BillingState = 'MI';
        acc3.BillingCountry = 'IT';
        acc3.Z_CAP_Sede_Legale__c = '21110';
        acc3.Z_Localita_sede_legale__c = 'Milano';
        acc3.Z_Provincia_sede_legale__c = 'MI';
        acc3.BillingCountry = 'IT';
        acc3.Z_Descrizione_Nazione__c = nazione.Id;
        acc3.Z_Macrocategoria__c='GG';
        acc3.Z_Da_Prospect__c = true;
        acc3.Z_Codice_Servizi__c = 'Test2';
        acc3.Z_MacroArea__c ='M1';
        acc3.Z_MacroCat__c = 'GG';
        acc3.Z_Stato_Fatt__c=false;
        acc3.Z_IdCliente__c='9999-02';
        accToInsert.add(acc3);

        insert accToInsert;

        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        acc = accList[0];

        List<Z_Destinazioni_Merce__c> dmList = new List<Z_Destinazioni_Merce__c>();
        List<Z_Macrofamiglia_Fatturata__c> mfList = new List<Z_Macrofamiglia_Fatturata__c>();
        List<Z_Banca_Cliente_Fatturabile__c> bcList = new List<Z_Banca_Cliente_Fatturabile__c>();



        Z_Destinazioni_Merce__c ldm = new Z_Destinazioni_Merce__c(Account__c = acc.Id,Z_Stato_DestMerce__c=false,Z_DM_Indirizzo__c='VIA PROVA 27',Z_DM_Ragione_Sociale__c='Acc dataCreator');
        dmList.add(ldm);
        Z_Macrofamiglia_Fatturata__c lmf = new Z_Macrofamiglia_Fatturata__c(Z_Account__c = acc.Id,Z_FTC_Assegnato__c= UserInfo.getUserId());
        mfList.add(lmf);
        Z_Banca_Cliente_Fatturabile__c lba = new Z_Banca_Cliente_Fatturabile__c(Z_Account__c = acc.Id, Z_IBAN__c ='IT12L1234512345123456789012');
        bcList.add(lba);

        List<Account> accList2 = [SELECT Id FROM Account WHERE Name = 'Acc self' LIMIT 1];
        Account accSelf = accList2[0];

        Z_Destinazioni_Merce__c ldm2 = new Z_Destinazioni_Merce__c(Account__c = accSelf.Id,Z_Stato_DestMerce__c=true,Z_DM_Indirizzo__c='Via da qui 23',Z_DM_Ragione_Sociale__c='Acc self');
        dmList.add(ldm2);

        insert dmList;
        insert mfList;
        insert bcList;
    }

    static testMethod void method1() {
        CreaDocumentoWEA.verifyPermissionUser();
        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        Account accWithRelated = accList[0];

        CreaDocumentoWEA.popolaRecord(accWithRelated.Id);


        Z_WEA_Documenti__c docWEAtoSave = new Z_WEA_Documenti__c();
        docWEAtoSave.Z_Tipo_Documenti__c = 'Altro';
        docWEAtoSave.Z_Utente_Inseritore__c = UserInfo.getUserId();
        docWEAtoSave.Z_ID_BA__c = 'ID BA';
        docWEAtoSave.Z_ID_MF__c = 'ID MF';
        docWEAtoSave.Z_ID_DM__c = 'ID DM';
        docWEAtoSave.Account__c = accWithRelated.Id;

        CreaDocumentoWEA.salvaDoc(docWEAtoSave);

    }

    static testMethod void method2() {
        List<Account> accList2 = [SELECT Id FROM Account WHERE Name = 'Acc dataCreatorNoOtherData' LIMIT 1];
        Account accNoRelated = accList2[0];
        CreaDocumentoWEA.popolaRecord(accNoRelated.Id);
    }

    static testMethod void method3() {
        List<Account> accSelf= [SELECT Id FROM Account WHERE Name = 'Acc self' LIMIT 1];
        Account acc = accSelf[0];
        CreaDocumentoWEA.popolaRecord(acc.Id);
    }

    static testMethod void method4() {

        Z_WEA_Documenti__c docWEAtoSave = new Z_WEA_Documenti__c();
        docWEAtoSave.Z_Tipo_Documenti__c = 'Altro';
        docWEAtoSave.Z_Utente_Inseritore__c = UserInfo.getUserId();
        docWEAtoSave.Z_ID_BA__c = 'ID BA';
        docWEAtoSave.Z_ID_MF__c = 'ID MF';
        docWEAtoSave.Z_ID_DM__c = 'ID DM';
        String idError = String.ValueOf(UserInfo.getUserId());
        docWEAtoSave.Account__c = idError;

        try{
            CreaDocumentoWEA.salvaDoc(docWEAtoSave);
        } catch(Exception e){
            System.debug('eccezione voluta per coprire la classe');
        }


    }

    static testMethod void testTriggerDOCWEA02() {

        //UserRole uR = [Select Id, Name From UserRole Where Name = 'SEG-R02' limit 1];
        User u = [Select Id, Name From User Where UserRole.Name like 'SEG-%' and isActive = true limit 1];
        System.RunAs(u){
            // Cerco un cliente in WEA e gli inserisco un DocWEA
            List<ProcessInstance> lpi = [SELECT CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
            FROM ProcessInstance
            WHERE TargetObject.Type='Account' and Status='Pending' limit 1];
            if(!lpi.isEmpty()) {

                Account acc1 = new Account();

                for(ProcessInstance pi : lpi) {
                    acc1.Id = pi.TargetObjectId;
                }

                Z_WEA_Documenti__c docWeaNew = new Z_WEA_Documenti__c();
                docWeaNew.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
                docWeaNew.Z_Utente_Inseritore__c = UserInfo.getName();
                docWeaNew.Account__c = acc1.Id;
                try{
                    insert docWeaNew;
                } catch (Exception e) {
                    system.debug('ALB docWeaNew - '+e);
                }
            }
        }

        Test.StartTest();
        User uGDPE = [Select Id, Name From User Where Alias = :Cost.DOCWEA_ALIAS_UTEGDPE and isActive = true limit 1];
        System.RunAs(uGDPE){
            // Cerco un cliente in WEA e gli inserisco un DocWEA
            List<ProcessInstance> lpi2 = [SELECT CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
            FROM ProcessInstance
            WHERE TargetObject.Type='Account' and Status='Pending' limit 1];
            if(!lpi2.isEmpty()) {

                Account acc2 = new Account();

                for(ProcessInstance pi : lpi2) {
                    acc2.Id = pi.TargetObjectId;
                }

                Z_WEA_Documenti__c docWeaNew2 = new Z_WEA_Documenti__c();
                docWeaNew2.Z_Tipo_Documenti__c = 'Evidenza Controllo SOX';
                docWeaNew2.Z_Utente_Inseritore__c = UserInfo.getName();
                docWeaNew2.Account__c = acc2.Id;
                try{
                    insert docWeaNew2;
                } catch (Exception e) {
                    system.debug('ALB docWeaNew2 - '+e);
                }

            }
        }
        Test.StopTest();

    }
}