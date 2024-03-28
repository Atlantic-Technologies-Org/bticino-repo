@isTest
public class Test_Codici_Contratti_Trigger{

    /* *******************************************
     * Test dei TRIGGER  Richiesta Codice Contratto		Z_RichiestaCodiceContratto__c
     * ***************************************** */

    //Rotatori 19/02/2016
    static testMethod void testTriggerRichiestaCodiceContratto(){

		Z_RichiestaCodiceContratto__c rcc	=	TestMethod_Data.createRichiestaCodiceContratto();
		insert rcc;

        ApexPages.StandardController controller1 = new ApexPages.StandardController (rcc);
        CodiciContattroExport	c			=	new CodiciContattroExport(controller1);

		//22/11/2016:ABorsani:aggiunta logica per bloccare cancellazione
		//Assegnazione codice per testare blocco cancellazione
		List<Z_CodiciContratto__c>	listCC = [select	id, Z_Assegnato__c
												from	Z_CodiciContratto__c
												where	Z_Richiesta__c=:rcc.Id and
														Z_Assegnato__c=false];

		listCC[0].Z_Assegnato__c = true;
		update listCC[0];

		try{

			delete rcc;
			system.assert(false,'cancellazione avvenuta nonostante la presenza di cun codice assegnato');

		}catch(Exception e){
			system.assert(true,'blocco cancellazione corretto perché presenta codice assegnato');
		}

	}

    //09/01/2018:MVitamia:aggiunto metodo
    @isTest
    public static void Test_AggiornaDescrDettaglioServInsert(){

        Z_RichiestaCodiceContratto__c RichiestaCodiceContr = TestMethod_Data.createRichiestaCodiceContratto();
		RichiestaCodiceContr.Z_TipoServizio__c = '11' ;
        RichiestaCodiceContr.Z_TipoContratto__c = '11' ;
        Insert RichiestaCodiceContr;
    }

    //09/01/2018:MVitamia:aggiunto metodo
    @isTest
    public static void Test_AggiornaDescrDettaglioServUpdate(){

        Z_RichiestaCodiceContratto__c RichiestaCodiceContr = [SELECT	Id, Z_DettServizi__c
        														FROM	Z_RichiestaCodiceContratto__c
        														LIMIT	1];

		RichiestaCodiceContr.Z_TipoServizio__c = '11' ;
		RichiestaCodiceContr.Z_DettServizi__c = 'IMM5A';
		RichiestaCodiceContr.Z_NOTE__c = 'Campo Aggiornato';
        update RichiestaCodiceContr;
    }

    //09/01/2018:MVitamia:aggiunto metodo
    @testSetup
	static void generateRecord(){

        Z_RichiestaCodiceContratto__c RichiestaCodiceContr = TestMethod_Data.createRichiestaCodiceContratto();
        Insert RichiestaCodiceContr;
    }
}