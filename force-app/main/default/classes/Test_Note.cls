/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  06/12/2017
*   Description:    Test class for NoteHandler Class and Note trigger
**/
@isTest
public class Test_Note {

    public static testmethod void test1(){
        Utility__c ut = new Utility__c();
        ut.Z_MDC_MM_OrOb__c = 'MM_ORDER';
        ut.Z_MDC_SM_OrOb__c = 'SM_ORDER';
        insert ut;
        Z_Codice_Oggetto__c codOgg = new Z_Codice_Oggetto__c();
        codOgg.Z_Ultimo_Utilizzato__c = 4998386;
        codOgg.Z_Oggetto__c = 'MM_ORDER';
        insert codOgg;
        system.debug('ut.Z_MDC_MM_OrOb__c: '+ut.Z_MDC_MM_OrOb__c);
        system.debug('query§§§ '+[SELECT Z_Ultimo_Utilizzato__c FROM Z_Codice_Oggetto__c WHERE Z_Oggetto__c = :ut.Z_MDC_MM_OrOb__c]);
        Z_Segnalazioni_Mercato__c segn = new Z_Segnalazioni_Mercato__c();
        segn.Z_MM_RagSoc_UteFin__c = 'test test';
        segn.Z_SM_TipoSegn__c = 'Documentazione';
        segn.Z_SM_DescrProb__c = 'problema';
        insert segn;
        Note nota = new Note();
        nota.ParentId = segn.Id;
        nota.body = 'test body';
        nota.Title = 'test title';
        insert nota;
        Attachment att = new Attachment();
        att.ParentId = segn.Id;
        att.body = blob.valueOf('test attach');
        att.Name = 'test title';
        insert att;
    }
}