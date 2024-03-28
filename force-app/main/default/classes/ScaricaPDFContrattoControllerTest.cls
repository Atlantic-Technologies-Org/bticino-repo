/**
 * Created by gabri on 18/12/2020.
 */

@IsTest
private class ScaricaPDFContrattoControllerTest {
    @IsTest
    static void testBehavior() {
        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        accInst.Name                    = 'test 1';
        accInst.Z_Macrocategoria_BT__c  = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_IDCliente__c           = Cost.CLINONACRM;
        accInst.Z_MacroCat__c           = Cost.MACROCAT_IQ;
        accInst.Z_Macrocategoria__c      = Cost.MACROCAT_CFI;
        accInst.Z_Categoria_BT__c       = '100 - INSTALLATORI GENERICI';
        accInst.Z_Stato_Fatt__c         = true;
        accInst.Z_Partita_IVA__c        = 'IT01440980124';
        accInst.Z_Codice_Fiscale__c     = 'GUOTTG55C13I312H';
        insert accInst;
        WFCAFGUtilities.stop = false;

        //Creazione cliente finale
        Account accFin = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        accFin.Name                     = 'test 2';
        accFin.Z_Macrocategoria_BT__c   = 'CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c            = Cost.MACROCAT_CFI;
        accFin.Z_Macrocategoria__c      = Cost.MACROCAT_CFI;
        accFin.Z_Categoria_BT__c        = 'CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c          = false;
        accFin.Z_Partita_IVA__c         = '';
        accFin.Z_Codice_Fiscale__c      = 'GUOTTG55C13I312H';
        accFin.Z_IDCliente__c           = Cost.CLINONACRM;
        insert accFin;
        WFCAFGUtilities.stop = false;

        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, accFin);
        insert imp;

        Contract contr = TestMethod_Data.createContrattoInst(imp, 'MH - MyHome WEB');
        insert contr;

        Z_RichiestaCodiceContratto__c ric = TestMethod_Data.createRichiestaCodiceContratto();
        insert ric;

        Z_CodiciContratto__c codContr = TestMethod_Data.createCodiciContratto(ric);
        codContr.Z_Contratto__c = contr.Id;
        insert codContr;

        ScaricaPDFContrattoController.getStatusContratto(contr.Id);
        Id codice = ScaricaPDFContrattoController.getIdCodiceContratto(contr.Id);
        ScaricaPDFContrattoController.allegaContratto(contr.Id,codice);

    }
}