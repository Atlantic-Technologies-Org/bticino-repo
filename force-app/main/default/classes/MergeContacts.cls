/**
*	Autore:			Ettore Scudo
*	Data creazione:	22/12/2016
*	Descrizione:	Classe controller per la pagina MergeContactsPage, per unire due contatti duplicati
*
*	Classi di test:	Test_MergeContacts
*	
**/
public without sharing class MergeContacts{
	
	Map<String, Merge_Contact_Mapping__mdt> MappaConfig = new Map<String, Merge_Contact_Mapping__mdt>([
																	Select id, attivo__c, Campo_Principale__c, Campo_VIncente__c, 
																			Ordine__c, Selezionabile__c, Tipo__c, Visibile__c, Nome_Campo__c
																	from Merge_Contact_Mapping__mdt
																	Where Attivo__c = true]);
																											
	public	Contact	cont1	{get; set;}
	public	Contact	cont2	{get; set;}
	public	Contact cont3	{get; set;}
	public	Contact cont4	{get; set;}
	public	Contact cont5	{get; set;}
	
	public	Contact ContattoPrimario	{get; set;}
	public	Contact ContattoSecondario	{get; set;}

	public	String	ConIdPar1			{get;set;}
	public	String	ConIdPar2			{get;set;}
	public	Boolean	isErrorPage			{get;set;}
    public	Boolean	isErrorPage2		{get;set;}
	public	String	ErrorMessagePage	{get;set;}

	public Integer	iPrimary			{get;set;}
	public Boolean	bPrimaryRO = false;
	public Boolean	bSalvaSuccess		{get;set;}
	public Boolean	ProfileEnable		{get;set;}
	public String	Intestazione1		{get;set;}
	public String	Intestazione2		{get;set;}
	public String	Intestazione1Agg	{get;set;}
	public String	Intestazione2Agg	{get;set;}
	public Boolean	bCreaCaso			{get;set;}
	
	public	List<Mapping>	listaCampi		{get;set;}
	public	List<Mapping>	listaTuttiCampi	{get;set;}
	
	public Map<String, List<Mapping>> mappaPadriFigli{get;set;}
	
	public Mapping mapg;
    public Mapping principale;
	public String MessaggioErrore;
    public String MessaggioErrore2; // da un warning invece di un errore e permette l'invio al BO
    
	public	Boolean	bSelezionabile	{get;set;}
	public	Boolean bEsiste			{get;set;}
	public	String	RoleNamePr		{get;set;}
	public	String	RoleNameSe		{get;set;}
    public	String	RolePrintPr		{get;set;}
	public	String	RolePrintSe		{get;set;}
	public	String	RegionOwnerPr	{get;set;}
	public	String	RegionOwnerSe	{get;set;}
	public	Boolean	bInoltrato		{get;set;}
	public	String	Notes			{get;set;}

	//11/12/2018:ABorsani: aggiunto per GDPR - Parte I
	String isRunMergeField = Contact.Z_isRunMerge__c.getDescribe().getName();
    //

	public class Mapping implements comparable
	{
		public	String	sNomeLabel			{get;set;}
		public	String	sNomeCampo			{get;set;}
		public	String	sCampoPrincipale	{get;set;}
		public	String	sCampoVincente		{get;set;}
		public	String	val1				{get;set;}
		public	String	val2				{get;set;}
		public	Boolean	selectable			{get;set;}
		public	Boolean	visible				{get;set;}
		public	String	sType				{get; set;}
		public	String	sScelta				{get;set{if(value==null){sScelta = '';}else{sScelta=value;}}}
		public	decimal	iOrder				{get; set;}
		
		public	List<SelectOption> options {get;set;}

		public Mapping()
		{
			selectable=false;
			visible=false;
			sScelta = '';
			val1 = '';
			val2 = '';
			sCampoPrincipale = '';
			sCampoVincente = '';
			iOrder = 0;
		}
		
		public Integer compareTo(Object compareTo)
		{
			mapping OrdinaMapping = (mapping)compareTo;
			if( iOrder == OrdinaMapping.iOrder) return 0;
			if( iOrder < OrdinaMapping.iOrder) return -1;
			return 1;
		}
	}
	
	public void SalvaAccount(){
		
		Database.DMLOptions dml = new Database.DMLOptions(); 
		dml.DuplicateRuleHeader.AllowSave = true;
		
		cont3 = new contact();
		cont4 = new contact();
		
		String ErroreSalvataggio = '';
		for(mapping mappaSalva : listaTuttiCampi)
		{           
            system.debug('§§§mappaSalva: ' +mappaSalva.sNomeCampo + ' --> ' +mappaSalva.sScelta);
            
			if((mappaSalva.sType == 'STRING' || mappaSalva.sType == 'TEXTAREA' || mappaSalva.sType == 'URL' || mappaSalva.sType == 'PHONE' 
			|| mappaSalva.sType == 'EMAIL' || mappaSalva.sType == 'PICKLIST'))
				cont3.put(mappaSalva.sNomeCampo, mappaSalva.sScelta);

			if(mappaSalva.sType == 'DOUBLE')
				cont3.put(mappaSalva.sNomeCampo, decimal.valueOf(mappaSalva.sScelta));

			if(mappaSalva.sType == 'BOOLEAN')
			{
				if(mappaSalva.sScelta == 'true')
					cont3.put(mappaSalva.sNomeCampo, TRUE);
				else
					cont3.put(mappaSalva.sNomeCampo, FALSE);
			}
			
			if(mappaSalva.sType == 'DATE')
			{ 
				if(mappaSalva.sScelta != '')
				{                    
					String SCELTA_DATA = mappaSalva.sScelta;
					string anno = SCELTA_DATA.substring(0,4);
					integer year = integer.valueOf(anno);
					string mese = SCELTA_DATA.substring(5,7);
					integer month = integer.valueOf(mese);
					string giorno = SCELTA_DATA.substring(8,10);
					integer day = integer.valueOf(giorno);
					date DataGiusta = date.newInstance(year, month, day);
					cont3.put(mappaSalva.sNomeCampo, DataGiusta);
				}
			}  

			if(mappaSalva.sType == 'FORMULA') 
				continue;
				
			if(mappaSalva.sNomeCampo == cost.Seleziona_Principale)
				cont3.Id = mappaSalva.sScelta;
		}
        
		//11/12/2018:ABorsani:aggiunto per GDPR Parte I
		cont3.Z_isRunMerge__c = true;
		
		Savepoint sp = Database.setSavepoint();
		
		try{
        //
        
			Database.update(cont3, dml);
			
			//11/12/2018:ABorsani:aggiunto per GDPR Parte I
			Contact tmpContWin = new Contact(Id				= cont3.Id,
											Z_isRunMerge__c = false);
			Database.update(tmpContWin, dml);
			//
			
			ErroreSalvataggio = UpdateAccountSecondario();
		
			if(bCreaCaso && ErroreSalvataggio == '')
			{
				CreaCaso(Cost.DeduplicaContatto);
			}
			
	        bSalvaSuccess = true;
        
        //11/12/2018:ABorsani:aggiunto per GDPR Parte I
		}catch(Exception e){
			
			Database.rollback(sp);
			systemMessage.messageError(e);
		}
		//
        
	}


	public string UpdateAccountSecondario()
	{
        Database.DMLOptions dml = new Database.DMLOptions(); 
		dml.DuplicateRuleHeader.AllowSave = true;
		
		string sErrore = '';
		cont4.Z_Stato_Nominativo__c = 'Cancellazione in corso'; 
		
		id checkID1 = ConIdPar1;
		id checkID2 = ConIdPar2;
		
		if(cont3.Id == checkID1)
			cont4.Id = ConIdPar2;
			
		if(cont3.Id == checkID2)
			cont4.Id = ConIdPar1;  

		Database.update(cont4, dml);
        variabilistatiche.runDeleteCampaignMember = false;
        
		List<Merge_Contact_Related_List__mdt> lists = [Select Object__c, Field__c, IsHardCopy__c
														from Merge_Contact_Related_List__mdt];
														
		Batch_MergedContactRelatedLists batch = new Batch_MergedContactRelatedLists();
		
		batch.listOfChilds		=	lists;
		batch.idContactTarget	=	cont3.Id;
		batch.idContactSource	=	cont4.Id;
		
		Database.executeBatch(batch);
		
		return sErrore; 
	}

	public MergeContacts()
	{
		listaCampi		= new List<Mapping>();
		listaTuttiCampi = new List<Mapping>();
		mappaPadriFigli = new Map<String, List<Mapping>>();
		
		ConIdPar1 = ApexPages.currentPage().getParameters().get('con1');
		ConIdPar2 = ApexPages.currentPage().getParameters().get('con2');

		mapg = new Mapping();
		
		isErrorPage		= false;
        isErrorPage2	= false;
		bSalvaSuccess	= false;
        bInoltrato		= false;
		ProfileEnable	= false;
		bCreaCaso		= false;
		
		Intestazione1		= '';
		Intestazione2		= '';
		Intestazione1Agg	= '';
		Intestazione2Agg	= '';
		Notes				= '';
		
		ErrorMessagePage	= null;
		
		Boolean bSelezionabile	= false;
		Boolean bEsiste 		= false;
		
		String RoleNamePr		= '';
		String RoleNameSe		= '';
        String RolePrintPr		= '';
		String RolePrintSe		= '';
		String RegionOwnerPr	= '';
		String RegionOwnerSe	= '';
		iPrimary = 0;
		
		UserPermission__c userPermission = UserPermission__c.getInstance();
		ProfileEnable=userPermission.Merge_Clienti_Fatt__c;
		bCreaCaso=userPermission.Merge_Crea_Caso__c;

		String ErrorePagina = ControlliPreliminari();
        
		if(ErrorePagina != null)
		{
			ErrorMessagePage = ErrorePagina;
			isErrorPage = true;
			return;
		}
		
        if(MessaggioErrore2 != null){
            isErrorPage2 = true;
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Warning,MessaggioErrore2));
        	return;
        }
        
		CreaTabella();
        cont5 = new Contact(id = principale.sScelta);
        
	}

	public String ControlliPreliminari()
	{
        system.debug('Controlli Preliminari');
		MessaggioErrore = null;
		ID Id1 = null;
		ID Id2 = null;
		
		if(ConIdPar1 == 'null'){ConIdPar1 = null;}
		if(ConIdPar2 == 'null'){ConIdPar2 = null;}
		
		//Esistenza Paramentri
		if(ConIdPar1 == null)
			MessaggioErrore = Label.Merge_Err_First_Contact;
		else
		{
			if(ConIdPar2 == null )
				MessaggioErrore = Label.Merge_Err_Second_Contact;
		}

		if(MessaggioErrore == null)
		{
		
			// Controllo del tipo di oggetti
			Id1 = Id.valueOf(ConIdPar1);
			Id2 = Id.valueOf(ConIdPar2);
			
			if(Schema.contact.SObjectType != Id1.getSobjectType())
				MessaggioErrore = Label.Merge_Err_First_No_Contact;
				
			if(MessaggioErrore == null && Schema.contact.SObjectType != Id2.getSobjectType())
				MessaggioErrore = Label.Merge_Err_Second_No_Contact;
		}
		
		// Merge dello stesso record
		if(MessaggioErrore == null && ConIdPar1 == ConIdPar2)
			MessaggioErrore = Label.Merge_Err_Same_Contact;
		

		// Controllo stato cliente
		if(MessaggioErrore == null)
		{
            cont1 = QueryContact(ConIdPar1);
            cont2 = QueryContact(ConIdPar2);
            
            if(cont1 == null || cont2 == null)
                MessaggioErrore = Label.Merge_Err_no_contact;
            else{
            	
                String ContattoAttivo1 = cont1.Z_Stato_Nominativo__c;
                String ContattoAttivo2 = cont2.Z_Stato_Nominativo__c;
    
                if(ContattoAttivo1 != cost.Stato_nominativo_Attivo || ContattoAttivo2 != cost.Stato_nominativo_Attivo)
                    MessaggioErrore = Label.Merge_Err_Contact_Status;
             	SelezionaPrimario();   
            }
            
		}
        //controllo codice abilitazione Web GG, blocco se entrambi sono presenti
        if(MessaggioErrore == null && cont1.Z_Cod_Abilitazione_Web_GG__c != null && cont2.Z_Cod_Abilitazione_Web_GG__c != null)
            MessaggioErrore2 = label.Merge_err_2_UtenzePortale;
        
		if(MessaggioErrore != null)
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,MessaggioErrore));

		return MessaggioErrore;
	}

	public void SelezionaPrimario()
	{
    /*   Escudo: uso il flag Portal user sul contatto per non fare query 
     	Cont1 = QueryContact(ConIdPar1);
        Cont2 = QueryContact(ConIdPar2);
        Integer PortUsers1 = Cont1.Portal_Users__r.size();
        Integer PortUsers2 = Cont2.Portal_Users__r.size();
    */
        Boolean PortUsers1 = Cont1.Z_UtentePortale__c;
        Boolean PortUsers2 = Cont2.Z_UtentePortale__c;
        
       system.debug('PortUsers1: ' + PortUsers1); 
       system.debug('PortUsers2: ' + PortUsers2);  
       
		//if(PortUsers1 > 0 && PortUsers2 > 0)
      	if(PortUsers1  && PortUsers2 )
            MessaggioErrore2 = label.Merge_err_2_UtenzePortale;
		//else if(PortUsers1 == 0 && PortUsers2 > 0){
        else if(!PortUsers1  && PortUsers2 ){
        	
            iPrimary = 2;
            ContattoPrimario = Cont2;
            ContattoSecondario = Cont1;
            bPrimaryRO = true;
        }
       	//else if(PortUsers1 > 0 && PortUsers2 == 0){
       	else if(PortUsers1  && !PortUsers2 ){
       		
            iPrimary = 1;
            ContattoPrimario = Cont1;
            ContattoSecondario = Cont2;
            bPrimaryRO = true;
            
        }else{
        	
            iPrimary = 1;
            ContattoPrimario = Cont1;
            ContattoSecondario = Cont2;
            bPrimaryRO = false;
        }
	} 

	public void CreaTabella() 
	{
		Set<String> Keys = MappaConfig.keyset();
		
		for(string chiave: Keys)
		{
			Merge_Contact_Mapping__mdt m = MappaConfig.get(chiave);
			if(m.Attivo__c)
			{
                
				Mapping mappaDesign = new Mapping();
				Mapping figli = new Mapping();
				
				mappaDesign.sNomeLabel 			= Schema.getGlobalDescribe().get('Contact').getDescribe().fields.getMap().get(m.Nome_Campo__c).getDescribe().getLabel();  
				mappaDesign.sNomeCampo			= m.Nome_Campo__c;
				mappaDesign.sCampoPrincipale	= m.Campo_Principale__c;
				mappaDesign.sCampoVincente		= m.Campo_Vincente__c;
				mappaDesign.visible				= m.Visibile__c;
				mappaDesign.selectable			= m.Selezionabile__c;
				
				if(cont1.get(m.Nome_Campo__c)==null)
					{mappaDesign.val1 = '';}
				else
				{
					mappaDesign.val1 = ''+cont1.get(m.Nome_Campo__c);
					if(m.Nome_Campo__c == 'FirstName')
					{
						Intestazione1= mappaDesign.val1;
					}
                    if(m.Nome_Campo__c == 'LastName')
					{
						Intestazione1Agg= mappaDesign.val1;
					}
				}
                
                if(cont2.get(m.Nome_Campo__c)==null)
                	{mappaDesign.val2 = '';} 
                else
                {
                    mappaDesign.val2 = ''+cont2.get(m.Nome_Campo__c);
                    if(m.Nome_Campo__c == 'FirstName')
                    {
                        Intestazione2= mappaDesign.val2;
                    }
                    if(m.Nome_Campo__c == 'LastName')
                    {
                        Intestazione2Agg= mappaDesign.val2;
                    }
                } 
				

				if(mappaDesign.sCampoVincente == 'SUM')
				{
					if(mappaDesign.val1 == '')
						{mappaDesign.val1 = '0';}
					if(mappaDesign.val2 == '')
						{mappaDesign.val2 = '0';}
					mappaDesign.sScelta = ''+(decimal.valueOf(mappaDesign.val1) + decimal.valueOf(mappaDesign.val2));
				}
				else if(mappaDesign.sCampoVincente == 'MAX')
				{
                    if(mappadesign.sNomeCampo == 'Z_Nominativo_Principale__c'){
                        if(mappaDesign.val1 == 'false' && mappaDesign.val2 == 'false')
                            mappaDesign.sScelta = 'false';
                        else
                            mappaDesign.sScelta = 'true';
                    }
                    else{
                    	
                        if(cont1.Z_UtentePortale__c )
                            mappaDesign.sScelta = mappaDesign.val1;
                        else if(cont2.Z_UtentePortale__c )
                            mappaDesign.sScelta = mappaDesign.val2;
                        else if(!cont1.Z_UtentePortale__c  && !cont2.Z_UtentePortale__c ){
                            
                            if(mappaDesign.val1 == 'false' && mappaDesign.val2 == 'false')
                                {
                                    mappaDesign.sScelta = 'false';
                                }
                            else
                                {
                                    mappaDesign.sScelta = 'true';
                                }
                            if(mappaDesign.val1 == 'Y' || mappaDesign.val2 == 'Y')
                                {
                                    mappaDesign.sScelta = 'Y';
                                }
                            else if(mappaDesign.val1 == 'N' || mappaDesign.val2 == 'N')
                                {
                                    mappaDesign.sScelta = 'N';
                                }
                            else
                                mappaDesign.sScelta = '';
                        }
                    }
				}
				
				if(iPrimary == 1 && mappaDesign.sCampoVincente != 'SUM' && mappaDesign.sCampoVincente != 'MAX')
				{
					if(mappaDesign.val1 == '' && mappaDesign.val2 != ''){mappaDesign.sScelta = mappaDesign.val2;}
					if(mappaDesign.val1 != '' && mappaDesign.val2 == ''){mappaDesign.sScelta = mappaDesign.val1;}
					if(mappaDesign.val1 != '' && mappaDesign.val2 != ''){mappaDesign.sScelta = mappaDesign.val1;}
					
					if(mappaDesign.val1 == '' && mappaDesign.val2 == ''){
						mappaDesign.sScelta = mappaDesign.val1;
						mappaDesign.visible=false;
					}
   
				}
				else if(iPrimary == 2 && mappaDesign.sCampoVincente != 'SUM' && mappaDesign.sCampoVincente != 'MAX')
				{
						if(mappaDesign.val1 == '' && mappaDesign.val2 != ''){mappaDesign.sScelta = mappaDesign.val2;}
						if(mappaDesign.val1 != '' && mappaDesign.val2 == ''){mappaDesign.sScelta = mappaDesign.val1;}
						if(mappaDesign.val1 != '' && mappaDesign.val2 != ''){mappaDesign.sScelta = mappaDesign.val2;}
						
						if(mappaDesign.val1 == '' && mappaDesign.val2 == '')
						{mappaDesign.sScelta = mappaDesign.val2;mappaDesign.visible=false;}

				}
				
				mappaDesign.options = new List<SelectOption>();				
				
					if (mappaDesign.val1 == mappaDesign.val2)
					{
						mappaDesign.options.add(new SelectOption(mappaDesign.val1,mappaDesign.val1));
						mappaDesign.selectable = false;
					}
					else
					{
						mappaDesign.options.add(new SelectOption(mappaDesign.val1,mappaDesign.val1));
						mappaDesign.options.add(new SelectOption(mappaDesign.val2,mappaDesign.val2));
					}
				
				mappaDesign.iOrder = m.Ordine__c;
				mappaDesign.sType = m.Tipo__c;
				listaTuttiCampi.add(mappaDesign);

				if(cont2 != null && m.Visibile__c)
					listaCampi.add(mappaDesign);

				if(mappaDesign.sCampoPrincipale != '' && mappaDesign.sCampoPrincipale != null)
				{
					if(mappaPadriFigli.containsKey(mappaDesign.sCampoPrincipale))
					{
						List<Mapping> listaFigliAggregati = mappaPadriFigli.get(mappaDesign.sCampoPrincipale);
						listaFigliAggregati.add(mappaDesign);
					}
					else
					{
						List<Mapping> listaFigliAggregati = new List<Mapping>();
						listaFigliAggregati.add(mappaDesign);
						mappaPadriFigli.put(mappaDesign.sCampoPrincipale, listaFigliAggregati);
					}
				}
                system.debug('sNomeCampo: '+mappaDesign.sNomeCampo+' --> §§§mappaDesign.val1: '+mappaDesign.val1 +
                			' mappaDesign.val2: '+mappaDesign.val2 + 'mappaDesign.type: '+mappaDesign.stype +
                			' sScelta: '+mappaDesign.sScelta);
			}// FINE ATTIVO
		}// FINE FOR

		SelPrincipale();
		listaCampi.sort();
		listaTuttiCampi.sort();
	}

	public Contact QueryContact(string ContactID){
		
		//26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
		String sQuery = 'SELECT Id, AccountId, RecordType.Name, OwnerId, Owner.Name, Owner.UserRole.Name, '+
								'Z_Note_Inoltro__c, Z_Stato_Nominativo__c,Owner.Z_Area__c,'+ //Owner.Z_Region_Utente__c,
								'(Select Id From Portal_Users__r) ';
		Set<String> Keys = MappaConfig.keyset();

		for(string chiave: Keys)
		{
			Merge_Contact_Mapping__mdt m = MappaConfig.get(chiave);
			if(m.Attivo__c)
				sQuery = sQuery +', ' + m.Nome_Campo__c ;
		}
		
        if(!sQuery.containsIgnoreCase('Z_UtentePortale__c'))
            sQuery += ', Z_UtentePortale__c' ;
		sQuery = sQuery + ' FROM Contact WHERE Id =: ContactID';
		
		List<Contact> cons = Database.query(sQuery);
		
		if(!cons.isEmpty())
			return cons[0];
		else
			return null;
	}
  
    public PageReference GoToContact()
	{
        PageReference paginaContact;
        
        if(!isErrorPage2)
			paginaContact = new PageReference('/'+principale.sScelta);
        else
            paginaContact = new PageReference('/'+ConIdPar1);
            
		return paginaContact;
	}

	public void ChangeOption()
	{
		if(cont2!=null)
		{
			String NewPrimary = '';
			for(Mapping primario : listaTuttiCampi)
			{
				if(primario.sNomeCampo == cost.Seleziona_Principale)
				{
					NewPrimary = primario.sScelta;
					break;
				}
			}
			
			if(ConIdPar1 == NewPrimary)
			{
				ContattoPrimario = cont1;
				ContattoSecondario = cont2;
			}
			else if(ConIdPar2 == NewPrimary)
			{
				ContattoPrimario = cont2;
				ContattoSecondario = cont1;
			}
		}
		
		CalcolaFigli();

	}

	public void CalcolaFigli()
	{
		Set<String> CampiPadre = mappaPadriFigli.keyset();
		String sceltaPadre;
		String val1Padre;
		
		for(String k: CampiPadre)
		{
			for(mapping m: listaTuttiCampi)
			{
				if(m.sNomeCampo == k)
				{
					sceltaPadre = m.sScelta;
					val1Padre = m.val1;
					break;
				}
			}

			List<mapping> listaFigliAggregati = mappaPadriFigli.get(k);
			for(mapping Figli: listaFigliAggregati)
			{
				if(sceltaPadre == val1Padre)
					Figli.sScelta = Figli.val1;
				else
					Figli.sScelta = Figli.val2;
			} // fine for listaFigliAggregati
			
		} // fine for CampiPadre  
	}
	
	public void CreaCaso(string CasoOggetto)
	{
        VariabiliStatiche.runCaseCostiTktFromMerge = true;  //edit EScudo 29/01/18 to fire trigger Caso_BI_BU_CostiTkts
        string IdContatto = '';
        
        if(MessaggioErrore2 == null)
			IdContatto = principale.sScelta;
        else
            IdContatto = ConIdPar1;
            
		case ticket = new case();
		ticket.Status = cost.Caso_Status_Chiuso;
		ticket.Origin = cost.Caso_Origin_ServAut;
		ticket.Z_Caso_Oggetto__c = CasoOggetto;
		ticket.Z_Caso_Servizio__c = cost.Caso_Servizio_AnagCont;
		ticket.AccountId = QueryContact(IdContatto).AccountId;
        ticket.ContactId = IdContatto;
		insert ticket;
	}

	public void InoltraBO()
	{
		cont3 = [select Id, Z_ReferenteOriginale__c, Duplicati_BO__c from Contact where Id =: ConIdPar1];
        
        if(cont3.Z_ReferenteOriginale__c != null){
			cont3.Duplicati_BO__c = true;
        	update cont3;
        }
        
        cont4 = [select Id, Z_ReferenteOriginale__c, Duplicati_BO__c from Contact where Id =: ConIdPar2];
        
        if(cont4.Z_ReferenteOriginale__c != null){
            cont4.Duplicati_BO__c = true;
            update cont4;
        }
        
        if(bCreaCaso)
        	CreaCaso(cost.Inoltro_BO);
        	
		bInoltrato = true;
        if(MessaggioErrore2 == null)
        	cont5 = new Contact(id = principale.sScelta);
        else
            cont5 = new Contact(id = ConIdPar1);
	}

	public void NonDoppio()
	{
		cont3 = [Select Id, Z_ReferenteOriginale__c, Z_Segnalatore__c
				From Contact
				Where Id =: ConIdPar1];
				
		cont3.Z_ReferenteOriginale__c	= null;
		cont3.Z_Segnalatore__c 			= null;
		update cont3;
		
		if(ConIdPar2 != null){
			
			cont4 = [Select Id, Z_ReferenteOriginale__c, Z_Segnalatore__c
					From Contact
					Where Id =: ConIdPar2];
					
			cont4.Z_ReferenteOriginale__c	= null;
			cont4.Z_Segnalatore__c			= null;
			update cont4;
		}
		
		if(bCreaCaso)
        	CreaCaso(Cost.Non_Doppio);
        	
		bSalvaSuccess = true;
	}
	
	public void SalvaNote()
	{
		update cont5;
		bSalvaSuccess = true;
		bInoltrato = false;
	}
	
	//12/02/16 Ettore Scudo: Aggiungo la scelta della ragione sociale: (richiamato in creatabella e piccola modifica in SalvaAccount)
	// Modificato quindi anche Creatabella
	
	public void SelPrincipale()
	{
		principale 				= new Mapping();
		principale.Selectable	= !bPrimaryRO;
		principale.Visible		= true;
		
		principale.options		= new List<SelectOption>();
		principale.sNomeLabel	= cost.Seleziona_Principale;
		principale.sNomeCampo	= cost.Seleziona_Principale; 
		principale.sType		= 'TEXT';
		principale.iOrder		= 5;
		principale.val1			= '';
		principale.val2			= '';
		principale.sScelta		= ContattoPrimario.Id;
		
		listaTuttiCampi.add(principale);
		listaCampi.add(principale);
		
		principale.options.add(new SelectOption(cont1.Id,principale.val1));
        principale.options.add(new SelectOption(cont2.Id,principale.val2));
	}
}