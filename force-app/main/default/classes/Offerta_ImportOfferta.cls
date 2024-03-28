/**
*	Autore:			Andrea Borsani
*	Data creazione: 18/09/2012
*	Descrizione:	Importa sull'offerta attuale i dati presenti sull'offerta dello stesso sistema
*	
**/
public with sharing class Offerta_ImportOfferta {

	public 	boolean				showTable	{get; set;}
	public 	List<CustOfferta> 	listOff		{get; set;}
	public 	Z_Offerta__c		tmpOff		{get; set;}
	
	//02/05/2018:ABorsani:aggiunto per CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
    public 	boolean 	need2RunBatch	{get; set;}
    public 	boolean 	isBatchRunning	{get; set;}
    //
	
	Id offId;
	Z_Offerta__c off;
	
	@testVisible
	static String invalidStateMsg = 'E\' possibile operare solo quando lo stato corrisponde a [';
	
	public Offerta_ImportOfferta(ApexPages.StandardController stdCtrl){
	
		try{
			
			listOff = new List<CustOfferta>();
			tmpOff	= new Z_Offerta__c();
			offId	= stdCtrl.getId();
			
			need2RunBatch 	= false;
			isBatchRunning 	= false;
			
			off 	= loadOfferta();
			
			isBatchRunning 	= off.Z_MassProcessing__c;
			
			searchOff();
			
		}catch(Exception e){
			
			off = new Z_Offerta__c();
			showTable = false;
			SystemMessage.messageError(e);
		}
	}
	
	Z_Offerta__c loadOfferta(){
		
		//02/05/2018:ABorsani:aggiunto campi Z_MassProcessing__c per CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
		return [select Id, Z_Tipo__c, Z_Stato__c, Z_MassProcessing__c, Z_NumeroRighe__c
				   from Z_Offerta__c 
				   where id=:offId];
	}
	
	//Verifica lo stato dell'offerta prima di effettuare l'operazione
	boolean checkStato(){
		
		boolean retVal 	= true;
		showTable 		= true;
		
		List<Z_Offerta__c> tmpListOff = new List<Z_Offerta__c>{loadOfferta()};
									
		if(tmpListOff.isEmpty()){
			showTable 	= false;
			retVal 		= false;
			SystemMessage.messageWarning('Nessun altro '+sObjectType.Z_Offerta__c.getLabel()+' trovato.');
		}else{
			
			Z_Offerta__c tmpOff = tmpListOff[0];
			
			//04/06/2018:ABorsani:aggiunto controllo per CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
			if(tmpOff.Z_MassProcessing__c){
				
				retVal 			= false;
				isBatchRunning 	= true;
				SystemMessage.messageWarning('Elaborazione in corso: uscire e rientrare nella pagina');
			}else
			//
				if(tmpOff.Z_Stato__c!=Cost.OFFERTA_STAGE_InLavorazione){
				
					retVal= false;
					SystemMessage.messageWarning(invalidStateMsg+
											Cost.OFFERTA_STAGE_InLavorazione+']. Stato attuale:['+tmpOff.Z_Stato__c+']');
				}
		}
		
		return retVal;
	}
	
	//07/02/2017:ABorsani:aggiunto
	public void searchOff(){

		listOff.clear();
			
		if(off.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
			
			String tipoOff = off.Z_Tipo__c;
			String tmpName = (String.isNotBlank(tmpOff.Name)? tmpOff.Name.trim():'');
			
			//16/05/2017:ABorsani: aggiunto campo Z_DescrizioneRichiesta__c per CRM-696:Import Offerta
			//02/05/2018:ABorsani: aggiunto campo Z_NumeroRighe__c, Z_MassProcessing__c per CRM-1008 Rendere Batch il processo di Importa del preventivo di sistema
			String query = 'select id, Name, Z_Listino__c, Z_Listino_ID__c, Z_NumeroRighe__c, Z_MassProcessing__c, '+
								'Z_Stato__c, Z_Richiedente__c, Z_DescrizioneRichiesta__c '+
							'from Z_Offerta__c '+
							'where Z_Tipo__c = :tipoOff and id!=:offId '+
									(String.isNotBlank(tmpName)? 'and name=:tmpName':'')+' '+
							'order by Name desc limit 1000';
			
			//Verifica numerosità
    		decimal minNum  = Offerta__c.getInstance().Z_MinNumRigheBatch__c;
			
			for(Z_Offerta__c off: Database.query(query))
				listOff.add(new CustOfferta(off, minNum));
				
			if(!listOff.isEmpty()){
				
				//04/06/2018:ABorsani:aggiunto controllo per CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
				if(off.Z_MassProcessing__c)
					SystemMessage.messageWarning('Elaborazione in corso: uscire e rientrare nella pagina');
				//
				
				showTable = true;
					
			}else
				SystemMessage.messageWarning('Nessun altro '+sObjectType.Z_Offerta__c.getLabel()+' trovato.');
			
		}else{
				
			showTable = false;
			SystemMessage.messageWarning(invalidStateMsg+
										Cost.OFFERTA_STAGE_InLavorazione+']. Stato attuale:['+off.Z_Stato__c+']');
		}
		
	}
	
	public pageReference Import(){
		
		PageReference retPage;
		Savepoint sp;
		
		try{
		
			if(!listOff.isEmpty() && checkStato()){
				
				Z_Offerta__c 	selOff;
				CustOfferta 	cOffSel;
				
				//Verifico la selezione di un'offerta
				for(CustOfferta cOff: listOff)
					if(cOff.selected){
						selOff 	= cOff.off;
						cOffSel	= cOff; 
						break;
					}
				
				if(selOff==null)
					return systemMessage.messageWarning('Selezionare un solo '+sObjectType.Z_Offerta__c.getLabel()); 
				
				//04/06/2018:ABorsani: aggiunta modalità esecuzione batch per CRM-1008 Rendere Batch il processo di Importa del preventivo di sistema
				if(!cOffSel.need2RunBatch){
				
					//Creo oggetti e variabili per chiamare il metodo di utilità
					List<Offerta_Utils.CustGrpRighe> 	listCustGrp 	= new List<Offerta_Utils.CustGrpRighe>();
					List<Z_Gruppo_offerta__c> 			listGrpOff 		= new List<Z_Gruppo_offerta__c>();
					Map<Id,Product2> 					mapProd 		= new Map<Id,Product2>();
					
					Id 									estListId 		= selOff.Z_Listino__c;
					Map<Id,Id> 							mapEstListPb 	= new Map<Id,Id>{selOff.Z_Listino__c=>selOff.Z_Listino_ID__c};
					
					//Preparo la struttura dei gruppi con le relative righe per la copia
					retPage = Offerta_Utils.RecuperaGrpRigOff(selOff, listCustGrp, listGrpOff, mapProd, estListId, mapEstListPb);
					if(retPage!=null)
						return retPage;
					
					sp = Database.setSavepoint();
					
					//Recupero i gruppi dell'offerta attuale e li elimino
					deleteGruppiOfferta(off.Id);
					
					selOff = Offerta_Utils.recuperaOfferta(selOff.Id);
					
					//Copio i dati della testata dall'offerta originale
					Z_Offerta__c offToUpd = updateTestataOfferta(selOff, off.Id);
					
					//Importazione gruppi e righe
					Offerta_Utils.InserisciGruppiRigheOfferta(offToUpd, listCustGrp, listGrpOff, mapProd);
					
				}else{
					
					//04/06/2018:ABorsani: aggiunto modalità esecuzione batch per CRM-1008 Rendere Batch il processo di Importa del preventivo di sistema
					update new Z_Offerta__c(Id	= off.Id,
		        							Z_MassProcessing__c = true);
		        	
			        //Esecuzione batch
			        Batch_ImportOfferta.Params param 	= new Batch_ImportOfferta.Params();
			        isBatchRunning 						= true;
					param.runImportTestataOff 			= true;
					param.offertaId2Process 			= off.Id;
					param.offertaId2Import				= selOff.Id;
					
					Database.executeBatch(new Batch_ImportOfferta(param));
					//
				}
				
				retPage = new PageReference('/'+off.Id);
				
			} //if(!listOff.isEmpty())
			
		}catch(Exception e){
			
			if(sp!=null)
				Database.rollback(sp);
			
			SystemMessage.messageError(e);
			
			retPage = null;
		}

		return retPage;
	}
	
	public class CustOfferta{
		
		public boolean 		selected		{get; set;}
		
		//02/05/2018:ABorsani: CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
		public boolean 		need2RunBatch	{get; set;}
		//
		
		public Z_Offerta__c	off				{get; set;}
		
		public CustOfferta(Z_Offerta__c off, decimal minNum){
			
			this.off 		= off;
			selected 		= false;
			
			//02/05/2018:ABorsani: CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
			need2RunBatch 	= (minNum!=null && ((decimal) off.Z_NumeroRighe__c>minNum));
			//
		}
	}
	
	//04/06/2018:ABorsani: creato metodo per CRM-1008: Rendere Batch il processo di Importa del preventivo di sistema
	public static void deleteGruppiOfferta(Id offId){
		
		delete [select id
				from Z_Gruppo_offerta__c
				where Z_offerta__c=:offId];
	}
	//
	
	public static Z_Offerta__c updateTestataOfferta(Z_Offerta__c selOff, Id offId2Upd){
		
		//Copio i dati della testata dall'offerta originale
		Z_Offerta__c offToUpd = new Z_Offerta__c(Id= offId2Upd);//off.Id);
		copiaCampiTestataOfferta(offToUpd,selOff);

		update offToUpd;
		
		return offToUpd;
	}
	
	public static void copiaCampiTestataOfferta(Z_Offerta__c offToUpd, Z_Offerta__c selOff){
		
		offToUpd.Z_Trasporto__c					= selOff.Z_Trasporto__c;
		offToUpd.Z_Tipo__c						= selOff.Z_Tipo__c;
		offToUpd.Z_TipoImballo__c				= selOff.Z_TipoImballo__c;
		offToUpd.Z_Tensione_CortoCircuito__c	= selOff.Z_Tensione_CortoCircuito__c;
		offToUpd.Z_TensioneSecondaria__c		= selOff.Z_TensioneSecondaria__c;
		offToUpd.Z_TensionePrimaria__c			= selOff.Z_TensionePrimaria__c;
		offToUpd.Z_TemperaturaAmbiente__c		= selOff.Z_TemperaturaAmbiente__c;
		offToUpd.Z_StatoApprovazione__c			= selOff.Z_StatoApprovazione__c;
		offToUpd.Z_Spedizione__c				= selOff.Z_Spedizione__c;
		offToUpd.Z_Sopralluogo__c				= selOff.Z_Sopralluogo__c;
		offToUpd.Z_Sistemi__c					= selOff.Z_Sistemi__c;
		offToUpd.Z_RegolazioniTensione__c		= selOff.Z_RegolazioniTensione__c;
		offToUpd.Z_Raffreddamento__c			= selOff.Z_Raffreddamento__c;
		offToUpd.Z_Quantita__c					= selOff.Z_Quantita__c;
		offToUpd.Z_PotenzaServizioContinuo__c	= selOff.Z_PotenzaServizioContinuo__c;
		offToUpd.Z_Portata__c					= selOff.Z_Portata__c;
		offToUpd.Z_PerditeVuoto__c				= selOff.Z_PerditeVuoto__c;
		offToUpd.Z_PerditeCarico__c				= selOff.Z_PerditeCarico__c;
		offToUpd.Z_Percentuale__c				= selOff.Z_Percentuale__c;
		//02/08/2016:ABorsani:CRM-443:sulla importazione il campo note NON deve essere più copiato
		//offToUpd.Z_Note__c						= selOff.Z_Note__c;
		offToUpd.Z_NoteSopralluogo__c			= selOff.Z_NoteSopralluogo__c;
		offToUpd.Z_NoteCommissioningCliente__c	= selOff.Z_NoteCommissioningCliente__c;
		offToUpd.Z_NoteCliente__c				= selOff.Z_NoteCliente__c;
		
		//18/02/2013:ABorsani: sostituito campo Z_NeutroTerra__c con Z_Neutro__c, Z_NeutroPercentuale__c, Z_Terra__c
		//offToUpd.Z_NeutroTerra__c				= selOff.Z_NeutroTerra__c;
		offToUpd.Z_Neutro__c					= selOff.Z_Neutro__c;
		offToUpd.Z_NeutroPercentuale__c			= selOff.Z_NeutroPercentuale__c;
		offToUpd.Z_Terra__c						= selOff.Z_Terra__c;
		
		offToUpd.Z_MaterialeConduttori__c		= selOff.Z_MaterialeConduttori__c;
		offToUpd.Z_MaterialeAvvolgimenti__c		= selOff.Z_MaterialeAvvolgimenti__c;
		offToUpd.Z_Listino__c					= selOff.Z_Listino__c;
		offToUpd.Z_Installazione__c				= selOff.Z_Installazione__c;
		offToUpd.Z_GruppoVettoriale__c			= selOff.Z_GruppoVettoriale__c;
		offToUpd.Z_GradoProtezioneIP__c			= selOff.Z_GradoProtezioneIP__c;
		offToUpd.Z_Frequenza__c					= selOff.Z_Frequenza__c;
		offToUpd.Z_FasePolo__c					= selOff.Z_FasePolo__c;
		offToUpd.Z_EsecutoreSopralluogo__c		= selOff.Z_EsecutoreSopralluogo__c;
		offToUpd.Z_CostoTrasporto__c			= selOff.Z_CostoTrasporto__c;
		offToUpd.Z_CostoImballo__c				= selOff.Z_CostoImballo__c;
		offToUpd.Z_Commissioning__c				= selOff.Z_Commissioning__c;
		offToUpd.Z_ClasseIsolamentoSecond__c	= selOff.Z_ClasseIsolamentoSecond__c;
		offToUpd.Z_ClasseIsolamentoPrimario__c	= selOff.Z_ClasseIsolamentoPrimario__c;
		offToUpd.Z_CadutaTensione__c			= selOff.Z_CadutaTensione__c;
		offToUpd.Z_Applicazione__c				= selOff.Z_Applicazione__c;
		offToUpd.Z_AltitudineInstallazione__c	= selOff.Z_AltitudineInstallazione__c;
		offToUpd.CurrencyIsoCode				= selOff.CurrencyIsoCode;
		
	}
	
}