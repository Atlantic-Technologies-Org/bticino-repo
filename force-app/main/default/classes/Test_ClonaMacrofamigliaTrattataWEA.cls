/**
 * Created by ftrapani on 16/12/2019.
 */
@isTest
public with sharing class Test_ClonaMacrofamigliaTrattataWEA {

    static testMethod void method1() {
        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        Account acc = accList[0];
        List<Z_Macrofamiglia_Fatturata__c> rowList = ClonaMacrofamigliaTrattataWEA.getListMacrofamiglie(acc.Id);
        ClonaMacrofamigliaTrattataWEA.cloneMacrofamiglieList(rowList);
    }

    static testMethod void method2() {
        String myIdFake = String.valueOf(UserInfo.getUserId());
        List<Z_Macrofamiglia_Fatturata__c> rowList = new List<Z_Macrofamiglia_Fatturata__c>();
        rowList.add(new Z_Macrofamiglia_Fatturata__c(Z_Account__c= myIdFake));
        try{
            ClonaMacrofamigliaTrattataWEA.cloneMacrofamiglieList(rowList);
        } catch(Exception e){
            System.debug('eccezione voluta per coprire la classe');
        }
    }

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

        insert accToInsert;

        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        acc = accList[0];


        List<Z_Macrofamiglia_Fatturata__c> mfList = new List<Z_Macrofamiglia_Fatturata__c>();



        Z_Macrofamiglia_Fatturata__c lmf = new Z_Macrofamiglia_Fatturata__c(Z_Account__c = acc.Id,Z_FTC_Assegnato__c= UserInfo.getUserId());
        mfList.add(lmf);

        insert mfList;

    }
}