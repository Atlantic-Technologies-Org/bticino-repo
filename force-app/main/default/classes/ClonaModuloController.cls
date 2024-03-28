/**
*
* Autore:       Carmine Barbuto
* Data:         08/09/2011
* Descrizione:  Classe per gestire la clonazione custom dei moduli. Vengono copiati solo
*				alcuni campi.
*
* Modifica:		01/03/2012:ABorsani: gestione clonazione moduli con tipi record OLD 
*
**/
public with sharing class ClonaModuloController {
	
	public Z_Intervento__c	modulo		{get; set;}
	public Z_Intervento__c	clonedMod	{get; set;}
	public Account 			acc			{get; set;}
	public custAcc 			accFinale	{get; set;}
	public boolean			error		{get; set;}
	
	public ClonaModuloController(ApexPages.StandardController stdCtrl)
	{
		// SCARICO MODULO PADRE
		String modID = stdCtrl.getId();		
		
		// 04/03/2012:ABorsani: aggiunto campo Z_CodiceAttivazione__c e Z_CodiceImpianto__c
		modulo =   [SELECT Id, Z_Stato__c, Z_CAT__c, RecordType.Id, Z_Tipo_Intervento__c, OwnerId, Z_InterventoPadre__c,Z_InstallatoreAnonimo__c,
						Z_Installatore__r.BillingPostalCode, Z_Installatore__r.BillingState, Z_Installatore__r.BillingCity, Z_Installatore__r.BillingStreet,
						Z_Installatore__r.Phone, Z_Installatore__r.Name, Z_Installatore__r.Z_Posta_Elettronica__c,Z_Installatore__c,RecordType.DeveloperName,
						Z_InstTxtRagSoc__c, Z_InstTxtProvincia__c, Z_InstTxtStreet__c,Z_InstTxtLocalita__c,Z_CliStreet__c,
						Z_InstTxtTelefono__c,Z_InstTxtEmail__c,Z_InstCAP__c,Z_CliRagSoc__c,Z_CliNome__c,Z_CliCognome__c,
						Z_CliLocalita__c,Z_CliCAP__c,Z_CliCellulare__c,Z_CliTelefono__c,Z_CliEmail__c,Z_CliProvincia__c,
						Z_Garanzia__c,Z_DirittoFisso__c,Z_DataGaranzia__c, Z_TipoImpianto__c, Z_Tipo_Impianto_Multi__c,
						Z_PostiEsterni__c,Z_PostiInterni__c,Z_CompVideocitofonia__c,Z_CompCentrale__c,Z_CompComandi_Mono__c,Z_CompSireneInt__c,
						Z_CompCavi__c,Z_CompDispositiviAgg__c,Z_CompSireneEst__c,Z_Montanti__c,Z_Centralini__c,Z_CompPulsantiera__c,Z_CompComandi__c,
						Z_Comandi__c,Z_Sensori_Parete__c,Z_Sensori_Incasso__c,Z_Sensori_Soffitto__c,Z_Attuatori__c,Z_Dimmer__c,Z_Unita_Controllo__c,
						Z_CompSCS__c,Z_Chiamate__c,Z_Derivatori__c,Z_Monitor__c,Z_DVR_NVR__c,Z_Telecamere__c,Z_Telecam_SpeedDome__c,Z_CompMontante__c,
						Z_TelefoniPivot__c,Z_CompTelefonia__c, Z_CodiceAttivazione__c , Z_CodiceImpianto__c
					FROM Z_Intervento__c 
					WHERE Id =: modID];
		//Z_Num_Intervento_Man__c,
		
		error = false;
		
		// COPIO CAMPI
		clonedMod = new Z_Intervento__c();
		
		// INFORMAZIONI
		clonedMod.Z_CAT__c 					= modulo.Z_CAT__c;
		//clonedMod.Z_Stato__c				= modulo.Z_Installatore__c!=null || modulo.Z_InstallatoreAnonimo__c? Cost.ModInt_STAGE_APERTO : Cost.ModInt_STAGE_BOZZA;
		clonedMod.Z_CodiceAttivazione__c 	= modulo.Z_CodiceAttivazione__c;
		clonedMod.Z_CodiceImpianto__c		= modulo.Z_CodiceImpianto__c;
		
		//04/04/2012:ABorsani: Se l'intervento è amministrativo lo stato è aperto alitrimenti bozza
		//clonedMod.Z_Stato__c				= Cost.ModInt_STAGE_BOZZA;
		if(modulo.Z_Tipo_Intervento__c== Cost.ModInt_RtName_Amm)
			clonedMod.Z_Stato__c		= Cost.ModInt_STAGE_APERTO; 
		else
			clonedMod.Z_Stato__c		= Cost.ModInt_STAGE_BOZZA;
		//clonedMod.Z_Num_Intervento_Man__c 	= modulo.Z_Num_Intervento_Man__c;
		
		//01/03/2012:ABorsani: gestione tipi record 
		String rtDevName= modulo.RecordType.DeveloperName;
		if(!rtDevName.endsWith('_DF')){
		
			//Qualora il tipo record finisce con "OLD" allora rimuovo la desinenza. In goni caso aggiunto il suffisso "_DF"
			// per identificare il tipo record "Draft"
			rtDevName = (rtDevName.endsWith('_OLD')? rtDevName.substring(0, rtDevName.indexOf('_OLD')) : rtDevName);
			if(rtDevName!= Cost.ModInt_RtName_Amm)
				rtDevName += '_DF';

			//Recupero il tipo record nuovo
			List<RecordType> listRt= [select id 
									  from RecordType
									  where sObjectType='Z_Intervento__c' and developerName= :(rtDevName)];	 
			
			if(!listRt.isEmpty())
				clonedMod.RecordTypeId = listRt[0].Id;
				
			else{
				SystemMessage.messageError('Non e\' possibile clonare il modulo poiché non esiste il tipo record ['+ rtDevName +']. '+
										   'Contattare eventualmente l\'amministratore di sistema.');
				error = true;
			} //else di if(!listRt.isEmpty())
		} //if(!rtDevName.endsWith('_DF'))
		else
			clonedMod.RecordTypeId = modulo.RecordTypeId;
			
		clonedMod.Z_Tipo_Intervento__c		= modulo.Z_Tipo_Intervento__c;
		
		//04/04/2012:ABorsani: commentata istruzione
		//clonedMod.OwnerId 					= modulo.OwnerId;
		
		clonedMod.Z_InterventoPadre__c 		= modulo.Z_InterventoPadre__c!=null? modulo.Z_InterventoPadre__c: modulo.id;
		
		//16/04/2012:ABorsani: commentata istruzione per consentire la ricerca dell'installatore
		////01/03/2012:ABorsani: a sistema ci sono alcuni moduli intervento che sono stati importati senza il flag ma con tipo record old
		//clonedMod.Z_InstallatoreAnonimo__c	= modulo.Z_Installatore__c==null? true : false; //modulo.Z_InstallatoreAnonimo__c;
		
		// INSTALLATORE
		clonedMod.Z_Installatore__c			= modulo.Z_Installatore__c;
		acc = new Account();
		acc.Name					 		= modulo.Z_Installatore__c!=null?modulo.Z_Installatore__r.Name: 			modulo.Z_InstTxtRagSoc__c;
		acc.BillingStreet			 		= modulo.Z_Installatore__c!=null?modulo.Z_Installatore__r.BillingStreet: 	modulo.Z_InstTxtStreet__c;
		acc.BillingState				 	= modulo.Z_Installatore__c!=null?modulo.Z_Installatore__r.BillingState:		modulo.Z_InstTxtProvincia__c;
		acc.BillingCity				 		= modulo.Z_Installatore__c!=null?modulo.Z_Installatore__r.BillingCity:		modulo.Z_InstTxtLocalita__c;
		acc.Phone					 		= modulo.Z_Installatore__c!=null?modulo.Z_Installatore__r.Phone:			modulo.Z_InstTxtTelefono__c;
		acc.Z_Posta_Elettronica__c	 		= modulo.Z_Installatore__c!=null? modulo.Z_Installatore__r.Z_Posta_Elettronica__c : modulo.Z_InstTxtEmail__c;
		acc.BillingPostalCode 				= modulo.Z_Installatore__c!= null? modulo.Z_Installatore__r.BillingPostalCode  : modulo.Z_InstCAP__c;
		
		
		clonedMod.Z_InstTxtRagSoc__c 		= modulo.Z_InstTxtRagSoc__c;
		//system.debug('$$$ Z_InstTxtRagSoc__c '+clonedMod.Z_InstTxtRagSoc__c);
		clonedMod.Z_InstTxtStreet__c		= modulo.Z_InstTxtStreet__c;
		clonedMod.Z_InstCAP__c				= modulo.Z_InstCAP__c;
		clonedMod.Z_InstTxtLocalita__c		= modulo.Z_InstTxtLocalita__c;
		clonedMod.Z_InstTxtProvincia__c		= modulo.Z_InstTxtProvincia__c;
		clonedMod.Z_InstTxtTelefono__c		= modulo.Z_InstTxtTelefono__c;
		clonedMod.Z_InstTxtEmail__c			= modulo.Z_InstTxtEmail__c;
		
		// CLIENTE
		
		//01/03/2012:ABorsani: i campi NON possono essere mostrati a video causa
		// 					   formula di predefault
		//Z_CliCognome 	--> IF( $RecordType.DeveloperName='AMMINISTRATIVO','BTICINO',null)
		//Z_CliNome   	--> IF( $RecordType.DeveloperName='AMMINISTRATIVO','-',null)
		//Z_CliStreet	--> IF( $RecordType.DeveloperName='AMMINISTRATIVO','Viale Borri, 231',null)
		//Z_CliCAP 		--> IF( $RecordType.DeveloperName='AMMINISTRATIVO', '21100',null)
		//Z_CliLocalita --> IF( $RecordType.DeveloperName='AMMINISTRATIVO','VARESE',null)
		//Z_CliProvincia--> IF( $RecordType.DeveloperName='AMMINISTRATIVO','VA',null)
		
		
		clonedMod.Z_CliRagSoc__c		 	= modulo.Z_CliRagSoc__c;
		clonedMod.Z_CliNome__c 				= modulo.Z_CliNome__c;
		clonedMod.Z_CliCognome__c 			= modulo.Z_CliCognome__c;
		clonedMod.Z_CliStreet__c 			= modulo.Z_CliStreet__c;
		clonedMod.Z_CliLocalita__c 			= modulo.Z_CliLocalita__c;
		clonedMod.Z_CliProvincia__c 		= modulo.Z_CliProvincia__c;
		clonedMod.Z_CliCAP__c				= modulo.Z_CliCAP__c;
		clonedMod.Z_CliTelefono__c 			= modulo.Z_CliTelefono__c;
		clonedMod.Z_CliCellulare__c 		= modulo.Z_CliCellulare__c;
		clonedMod.Z_CliEmail__c 			= modulo.Z_CliEmail__c;
		
		//Creazione account custom
		accFinale = new custAcc(modulo);

		// DATI GENERALI INTERVENTO
		clonedMod.Z_Garanzia__c 			= modulo.Z_Garanzia__c;
		clonedMod.Z_DirittoFisso__c 		= modulo.Z_DirittoFisso__c;
		clonedMod.Z_DataGaranzia__c 		= modulo.Z_DataGaranzia__c;
		//clonedMod.Z_DataRichiesta__c		= modulo.Z_DataRichiesta__c;
		
		//DATI IMPIANTO
		clonedMod.Z_TipoImpianto__c			= modulo.Z_TipoImpianto__c;
		clonedMod.Z_Tipo_Impianto_Multi__c	= modulo.Z_Tipo_Impianto_Multi__c;
		clonedMod.Z_PostiEsterni__c			= modulo.Z_PostiEsterni__c;
		clonedMod.Z_PostiInterni__c			= modulo.Z_PostiInterni__c;
		clonedMod.Z_CompVideocitofonia__c	= modulo.Z_CompVideocitofonia__c;
		clonedMod.Z_CompCentrale__c			= modulo.Z_CompCentrale__c;
		clonedMod.Z_CompComandi_Mono__c		= modulo.Z_CompComandi_Mono__c;
		clonedMod.Z_CompSireneInt__c		= modulo.Z_CompSireneInt__c;
		clonedMod.Z_CompCavi__c				= modulo.Z_CompCavi__c;
		clonedMod.Z_CompDispositiviAgg__c	= modulo.Z_CompDispositiviAgg__c;
		clonedMod.Z_CompSireneEst__c		= modulo.Z_CompSireneEst__c;
		clonedMod.Z_Montanti__c				= modulo.Z_Montanti__c;
		clonedMod.Z_Centralini__c			= modulo.Z_Centralini__c;
		clonedMod.Z_CompPulsantiera__c		= modulo.Z_CompPulsantiera__c;
		clonedMod.Z_CompComandi__c			= modulo.Z_CompComandi__c;
		clonedMod.Z_Comandi__c				= modulo.Z_Comandi__c;
		clonedMod.Z_Sensori_Parete__c		= modulo.Z_Sensori_Parete__c;
		clonedMod.Z_Sensori_Incasso__c		= modulo.Z_Sensori_Incasso__c;
		clonedMod.Z_Sensori_Soffitto__c		= modulo.Z_Sensori_Soffitto__c;
		clonedMod.Z_Attuatori__c			= modulo.Z_Attuatori__c;
		clonedMod.Z_Dimmer__c				= modulo.Z_Dimmer__c;
		clonedMod.Z_Unita_Controllo__c		= modulo.Z_Unita_Controllo__c;
		clonedMod.Z_CompSCS__c				= modulo.Z_CompSCS__c;
		clonedMod.Z_Chiamate__c				= modulo.Z_Chiamate__c;
		clonedMod.Z_Derivatori__c			= modulo.Z_Derivatori__c;
		clonedMod.Z_Monitor__c				= modulo.Z_Monitor__c;
		clonedMod.Z_DVR_NVR__c				= modulo.Z_DVR_NVR__c;
		clonedMod.Z_Telecamere__c			= modulo.Z_Telecamere__c;
		clonedMod.Z_Telecam_SpeedDome__c	= modulo.Z_Telecam_SpeedDome__c;
		clonedMod.Z_CompMontante__c			= modulo.Z_CompMontante__c;
		clonedMod.Z_TelefoniPivot__c		= modulo.Z_TelefoniPivot__c;
		clonedMod.Z_CompTelefonia__c		= modulo.Z_CompTelefonia__c;
		
	}
	
	// METODO DI CLONAZIONE CUSTOM
	public Pagereference customClone() {
		try {
			insert clonedMod;
			return new Pagereference('/' + clonedMod.Id+'/e?retURL='+clonedMod.Id);

		} catch (Dmlexception dml) {
			Apexpages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,dml.getMessage()));
			return null;
		}	
	}
	
	public class custAcc {
		
		public String ragSoc	{get; set;}
		public String nome		{get; set;}
		public String cogn		{get; set;}
		public String via		{get; set;}
		public String cap		{get; set;}
		public String citta		{get; set;}
		public String prov		{get; set;}

		public custAcc(Z_Intervento__c modInt){
			
			ragSoc 	= modInt.Z_CliRagSoc__c;
			nome 	= modInt.Z_CliNome__c;
			cogn	= modInt.Z_CliCognome__c;
			via		= modInt.Z_CliStreet__c;
			cap		= modInt.Z_CliCAP__c;
			citta	= modInt.Z_CliLocalita__c;
			prov	= modInt.Z_CliProvincia__c;
		}
	}
}