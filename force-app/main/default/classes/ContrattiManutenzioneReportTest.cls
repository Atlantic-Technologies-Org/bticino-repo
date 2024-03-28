/**
 * Created by Gabriele Vitanza on 18/12/2020.
 */

@IsTest
public with sharing class ContrattiManutenzioneReportTest {
    @IsTest
    static void testBehavior(){

        String accInstName    = 'cliente installatore';
        String accFinName     = 'cliente finale';


        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        accInst.Name                    = accInstName;
        accInst.Z_Macrocategoria_BT__c  = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_MacroCat__c           = Cost.MACROCAT_IQ;
        accInst.Z_Categoria_BT__c       = '100 - INSTALLATORI GENERICI';
        accInst.Z_Stato_Fatt__c         = true;
        accInst.Z_Partita_IVA__c        = 'IT01440980124';
        accInst.Z_Codice_Fiscale__c     = 'GUOTTG55C13I312H';
        insert accInst;
        WFCAFGUtilities.stop = false;

        //Creazione cliente finale
        Account accFin = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        accFin.Name                     = accFinName;
        accFin.Z_Macrocategoria_BT__c   = 'CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c            = Cost.MACROCAT_CFI;
        accFin.Z_Categoria_BT__c        = 'CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c          = false;
        accFin.Z_Partita_IVA__c         = '';
        accFin.Z_Codice_Fiscale__c      = 'GUOTTG55C13I312H';
        insert accFin;
        WFCAFGUtilities.stop = false;

        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, accFin);
        insert imp;

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        update imp;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = accInst.Id;
        con.Z_Serial_Number_UM__c = 'N120C4529915';
        con.status = Cost.CONTRACT_STATUS_BOZZA;
        con.Z_Data_Scadenza__c = Date.today().addDays(40);
        con.Z_Data_Prima_Manutenzione__c = Date.today();
        insert con;


        Profile p = TestMethod_Data.getProfileByName('Z_STC_ADM');
        User u = TestMethod_Data.createUser();
        u.ProfileId=p.Id;
        insert u;



        // Test CLASSE:
        // ContrattiInScadenzaReport
        // ContrattiManutenzioneReport
        //
        // Recupero la pagina x ContrattiInScadenza
        ContrattiInScadenzaReport cisr = new ContrattiInScadenzaReport();

        // Recupero la pagina x ContrattiManutenzione
        System.runAs(u){
            ContrattiManutenzioneReport cmr = new ContrattiManutenzioneReport();
        }

        ContrattiManutenzioneReport cmr2 = new ContrattiManutenzioneReport();

        //Forzatura scadenza contratto
        con.status = Cost.CONTRACT_STATUS_SCADUTO;
        update con;

        cisr = new ContrattiInScadenzaReport();

        Test.stopTest();
    }
}