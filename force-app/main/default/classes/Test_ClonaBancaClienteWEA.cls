/**
 * Created by ftrapani on 16/12/2019.
 */
@isTest
public with sharing class Test_ClonaBancaClienteWEA {

    static testMethod void method1() {
        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        Account acc = accList[0];
        List<Z_Banca_Cliente_Fatturabile__c> rowList = ClonaBancaClienteWEA.getListBancaCliente(acc.Id);
        ClonaBancaClienteWEA.cloneBancaClienteList(rowList);
    }

    static testMethod void method2() {
        String myIdFake = String.valueOf(UserInfo.getUserId());
        List<Z_Banca_Cliente_Fatturabile__c> rowList = new List<Z_Banca_Cliente_Fatturabile__c>();
        rowList.add(new Z_Banca_Cliente_Fatturabile__c(Z_Account__c= myIdFake));
        try{
            ClonaBancaClienteWEA.cloneBancaClienteList(rowList);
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

        insert accToInsert;

        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        acc = accList[0];

        List<Z_Banca_Cliente_Fatturabile__c> bcList = new List<Z_Banca_Cliente_Fatturabile__c>();

        Z_Banca_Cliente_Fatturabile__c lba = new Z_Banca_Cliente_Fatturabile__c(Z_Account__c = acc.Id, Z_IBAN__c ='IT12L1234512345123456789012');
        bcList.add(lba);

        insert bcList;
    }
}