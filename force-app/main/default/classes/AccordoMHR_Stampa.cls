/**
*	Autore:			Andrea Borsani
*	Data creazione: 28/09/2015
*	Descrizione:	Stampa PDF dell'accordo MHR
*
*	Modifica:	01/12/2015 Roberto
*	Classe di Test: Test_AccordiMHR
**/
public with sharing class AccordoMHR_Stampa {

	public String				accMHRId	{get; set;}
    public String				annoAS 		{get; set;}
    public String				indLav 		{get; set;}
    public String				ragSocCli 	{get; set;}
    public String				streetCli 	{get; set;}
    public String				locaCli 	{get; set;}
    public String				valid 		{get; set;}
    Public String				titoloStampa {get; set;}
    public static Boolean 		txtCoMkt	{get; set;}
    public static Boolean 		txtData		{get; set;}
    public static Boolean 		txtImporto	{get; set;}
    public static String		SerieCivile {get; set;}

    public static Boolean		noCoMKT  {get; set;}
    public static String        CapCoMKT {get; set;}
    public static String        CapRiservatezza {get; set;}
    public static String        CapDurata {get; set;}
    public static String        CapRisoluzione {get; set;}
    public static String        CapDLGS {get; set;}
    public static String        CapIntegrazioni {get; set;}
    public static String        CapForo {get; set;}
    public static String		obbImm_3A {get; set;}

    public transient 	Z_AccordoMHR__c		accMHR 		{get; set;}
    transient Account			acc 		{get; set;}

    public transient String		dataAccordo {get; set;}
    public transient String		dataAcquisizione {get; set;}
    public transient String 	dataConsAbitaz	{get; set;}
		/* Roberto 16/01/2019 */
		public transient String   tipoAccordo {get; set;}
		public transient String 	trimPrimoOrdine	{get; set;}
		public transient String 	anniGaranzia	{get; set;}
		public transient Boolean 	garanzia	{get; set;}
		public transient String   estGar {get; set;}
		public transient String   estGar3MH  {get; set;}
		public transient String   estGar4MH  {get; set;}

    public transient String		currencyCode	{get; set;}

    public transient String 	numAbitaz	{get; set;}


	public transient String		streetlav	{get; set;}
	public transient String		localLav	{get; set;}

	public transient String		dtToday		{get; set;}

	public transient List<Dotazione> listDotaz		{get; set;}
	public transient List<Contributo> listContrib	{get; set;}

	public transient List<String> ListObbBt {get; set;}
	public transient List<String> ListObbBtDescr {get; set;}
  public transient List<String> ListObbBtPrn {get; set;}

	public boolean isReadOnly	{get; set;}
	public boolean predisp 	{get; set;}
	public Integer sCoMKT = 0;

	public AccordoMHR_Stampa(ApexPages.StandardController stdCtrl){

		try{

			accMHRId = stdCtrl.getId();
			txtCoMkt = false;
			txtData	 = false;
			txtImporto = false;

			listDotaz 	= new List<Dotazione>();
			listContrib = new List<Contributo>();
			//ListObbBt = new List<String>();

	        accMHR  = [Select Id, Name, Z_Progetto__r.Name, z_Progetto__r.Z_ID_Opportunit__c,
	        			   z_Progetto__r.Z_Indirizzo__c, z_Progetto__r.Z_citta__c,
	        			   z_Progetto__r.Z_Provincia__c, z_Progetto__r.Z_CAP__c,
	        			   z_Progetto__r.Z_Nazione__c, Z_Stato__c, Z_Account__c,
	        			   Z_DataCreazione__c, CurrencyIsoCode, Z_DataConsegnaAbitaz__c,
	        			   Z_Numero_Unit__c, Z_Codice__c,Z_FirmaAccordo__c, Z_SerieCivile__c,
	        			   Z_Descrizione__c,Z_srl_RagSoc__c, Z_srl_CAP__c, Z_srl_Loc__c,
	        			   Z_srl_Prov__c, Z_srl_Indirizzo__c,Z_srl_NumCiv__c,Z_In_Trattativa__c,
	        			   Z_Data_Acquisizione__c,Z_ObblighiBT__c,
									 // Roberto 16/01/2019
									 // TrimPrevPrimoOrdine__c
									 TrimPrimoOrdine__c, Anni_Garanzia__c,Z_Tipo_Accordo__c, Garanzia__c,
	        			   //Estrazione dotazioni
	        			   (Select Id, Z_AccordoMHR__c, Z_Capitolato__c, Z_Predisp__c, Z_Note__c,
									Z_Funzione__c, Z_OpzioneFunz__c
							 From DotazAccordoMHR__r),

						   //Estrazione contributi
							(Select id, Z_Tipo__c, Z_Data__c, Z_Note__c, Z_Importo__c
							 from ContributiMHR__r)
	        		  From Z_AccordoMHR__c
	        		  where Id = :accMHRId];

	        isReadOnly = true;
	        ListObbBtPrn = new List<String>();

	        ListObbBt = String.IsNotBlank(accMHR.Z_ObblighiBT__c) ? accMHR.Z_ObblighiBT__c.split(';') : new List<String>();

	        IF (!ListObbBt.isEmpty() ) {
	        	for(Integer i=0; i<ListObbBt.size(); i++) {
	        	 	if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_A )
	        	 		ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_A );

	        	 	if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_B)
						ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_B);

					if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_C)
						ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_C);

					if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_D)
						ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_D);

					if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_E)
						ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_E);

					if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_F)
						ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_F + accMHR.Anni_Garanzia__c +  Util_AccordoMHR.ObbBtExt_F1);

					if ( ListObbBt[i] == Util_AccordoMHR.ObbBt_G)
						ListObbBtPrn.Add( Util_AccordoMHR.lIndexOBt[i] + Util_AccordoMHR.ObbBtExt_G);

 	        	 }
 	        	 // Aggiungo la dicitura Utilizzo Logo
 				 ListObbBtPrn.Add(Util_AccordoMHR.lIndexOBt[ListObbBt.size()] + Util_AccordoMHR.ObbBtExt_H );

	        } else {
	        	ListObbBtPrn.Add( Util_AccordoMHR.indexA + Util_AccordoMHR.ObbBtExt_H );
	        }

	        // Definizione della numerazione dei capitoli in base alla presenza di contrinuti o no
	        noCoMKT = accMHR.ContributiMHR__r.IsEmpty();
	        sCoMKT = accMHR.ContributiMHR__r.Size();
	        // Roberto 20/04/2018
	        // Per gestire il pregresso, dove lìuso dei loghi era contenuto nei contributi e non
	        // negli obblighi, controllo se esiste nell'oggetto contributo una voce sola e,
	        // se quella voce corrisponde all'utilizzo loghi, lo considero nullo perchè
	        // ora fa parte degli obblighi.

	        if (sCoMKT == 1) {
	        	Z_ContributoMHR__c con = accMHR.ContributiMHR__r;

	        	if (con.Z_Tipo__c == Util_AccordoMHR.ContrUtilLogo)
	  		         noCoMKT = true;
	        }
	        // Impostazione numerazione capitoli
	        CapCoMKT = noCoMKT ? '' : '5. ';
	        CapRiservatezza = noCoMKT ? '5. ' : '6. ';
	        CapDurata = noCoMKT ? '6. ' : '7. ';
	        CapRisoluzione = noCoMKT ? '7. ': '8. ';
	        CapDLGS = noCoMKT ? '8. ' : '9. ';
    		CapIntegrazioni = noCoMKT ? '9. ' : '10. ';
    		CapForo = noCoMKT ? '10. ' : '11. ';


	        // Creo la stringa per il titolo in Bozza o Definitivo
	        if (accMHR.Z_In_Trattativa__c)
	        	titoloStampa = Util_AccordoMHR.prnTitleCopy;
	        else
	        	titoloStampa = Util_AccordoMHR.prnTitle;

	        // Creo la stringa delle Serie Civile per la stampa
	        if (accMHR.Z_SerieCivile__c != null) {
							SerieCivile = accMHR.Z_SerieCivile__c;
							// Roberto 23/01/2019
	        	//SerieCivile = accMHR.Z_SerieCivile__c.ReplaceAll(';',' - ');
						}

	        if( (accMHR.Z_Stato__c == Util_AccordoMHR.STAGE_Acquisito && accMHR.Z_FirmaAccordo__c )
	             || accMHR.Z_In_Trattativa__c ){

				isReadOnly = false;
				predisp = false;
				// Roberto 16/01/2019
				// obbImm_3A =  Util_AccordoMHR.obbImm_A
				obbImm_3A = (accMHR.Z_Tipo_Accordo__c == 'Smart' ? Util_AccordoMHR.obbImm_A1 : Util_AccordoMHR.obbImm_A);

				map<String, Dotazione> mapDotaz = new map<String, Dotazione>();

				for(Z_DotazAccordoMHR__c damhr: accMHR.DotazAccordoMHR__r)
					if (damhr.Z_Funzione__c != null )  {
						if (damhr.Z_Predisp__c && !predisp) {
							system.debug('BOBH2O CI SONO PREDISPOSIZIONI ' + predisp);
							// Roberto 16/01/2019
							//obbImm_3A = Util_AccordoMHR.indexA + Util_AccordoMHR.obbImm_A;
							obbImm_3A = Util_AccordoMHR.indexA + (accMHR.Z_Tipo_Accordo__c == 'Smart' ? Util_AccordoMHR.obbImm_A1 : Util_AccordoMHR.obbImm_A);
							predisp = true;

						}
						mapDotaz.put(damhr.Z_Funzione__c.toLowerCase(), new Dotazione(damhr));
					}
					system.debug('BOBH2O PREDISP ' + predisp);

				for(picklistEntry pkl: Z_DotazAccordoMHR__c.Z_Funzione__c.getDescribe().getPickListValues())
		        	if (pkl.isActive() && mapDotaz.ContainsKey(pkl.getValue().toLowerCase()))
		        		  listDotaz.add(mapDotaz.get(pkl.getValue().toLowerCase())) ;

		        /* Per stampare le voci contributi in stampa come sono presenti
		           nel campo, creo una mappa dei tipo contributi per poi utilizzarla
		           ricercando la chiave
		        */
		        map<String, Contributo> mapContr = new map<String, Contributo>();
		        for(Z_ContributoMHR__c contrib: accMHR.ContributiMHR__r)
		        	if (contrib.Z_tipo__c != null)
		        		mapContr.put(contrib.Z_tipo__c.toLowerCase(), new Contributo(contrib));

			    /* Si crea un oggetto di tipo pickjListEntry e lo scorro. Per ogni singolo elemento
			       verifico se è presente nella mappa e lo aggiungo alla lista dei contribiti
			       che risulterà nell'ordine corretto.
			    */
			    for(picklistEntry pkl: Z_ContributoMHR__c.Z_tipo__c.getDescribe().getPickListValues())
		        	if (pkl.isActive() && mapContr.ContainsKey(pkl.getValue().toLowerCase()))
		        		  listContrib.add(mapContr.get(pkl.getValue().toLowerCase())) ;


		        dataAccordo 	= (accMhr.Z_DataCreazione__c!=null? accMhr.Z_DataCreazione__c.format() : '-');
		        dataConsAbitaz 	= (accMhr.Z_DataConsegnaAbitaz__c!=null? accMhr.Z_DataConsegnaAbitaz__c.format() : '-');
		        dataAcquisizione= (accMhr.Z_Data_Acquisizione__c!=null ? accMhr.Z_Data_Acquisizione__c.format() : '-');
		        numAbitaz		= (accMHR.Z_Numero_Unit__c!=null? accMHR.Z_Numero_Unit__c.format() : '-');
						anniGaranzia = accMHR.Anni_Garanzia__c + ' anni';
						garanzia = accMHR.Garanzia__c;
		        currencyCode	= (accMHR.CurrencyIsoCode=='EUR'?'€':accMHR.CurrencyIsoCode);
						tipoAccordo = ( accMHR.Z_Tipo_Accordo__c=='Smart' ? 'S' : 'M' );
						estGar = ( accMHR.Z_Tipo_Accordo__c=='Smart'? Util_AccordoMHR.estGarS : Util_AccordoMHR.estGarM );
						estGar3MH = ( accMHR.Z_Tipo_Accordo__c=='Smart'? '' : Util_AccordoMHR.estGar3MH );
						estGar4MH = ( accMHR.Z_Tipo_Accordo__c=='Smart'? '' : Util_AccordoMHR.estGar4MH );

		        // Data Accordo
		        date myDate = date.today();
		        dtToday		= myDate.format();

		        // Indirizzo Lavoro
		        indLav = accMHR.z_Progetto__r.Z_Indirizzo__c + ' ';

		        acc = [Select Id, Name, BillingStreet, ADSF__HouseNumber__c, BillingCity,
		        			  BillingState, BillingPostalCode
		        		 From Account Where Id = :accMHR.Z_Account__c];

		        //ragSocCli	= (!isEmptyVal(acc.Name)? acc.Name : '');
		        //streetCli 	= (!isEmptyVal(acc.BillingStreet)? acc.BillingStreet : '')+ (!isEmptyVal(acc.ADSF__HouseNumber__c)?', ' + acc.ADSF__HouseNumber__c:'') ;
		        //locaCli		= (!isEmptyVal(acc.BillingCity)? acc.BillingCity : '')+ (!isEmptyVal(acc.BillingPostalCode)? ' ' +  acc.BillingPostalCode:'') +
		        //								(!isEmptyVal(acc.BillingState)?' ' + acc.BillingState:'');

		        ragSocCli	= (!isEmptyVal(accMHR.Z_srl_RagSoc__c)? accMHR.Z_srl_RagSoc__c : acc.Name);
		        streetCli 	= (!isEmptyVal(accMHR.Z_srl_Indirizzo__c) ? accMHR.Z_srl_Indirizzo__c : acc.BillingStreet ) + (!isEmptyVal(accMHR.Z_srl_NumCiv__c)?', ' + accMHR.Z_srl_NumCiv__c :', '+acc.ADSF__HouseNumber__c) ;
		        locaCli		= (!isEmptyVal(accMHR.Z_srl_Loc__c) ? accMHR.Z_srl_Loc__c : acc.BillingCity)+
		                      (!isEmptyVal(accMHR.Z_srl_CAP__c) ? ' ' +  accMHR.Z_srl_CAP__c : '' + acc.BillingPostalCode) +
		        			  (!isEmptyVal(accMHR.Z_srl_Prov__c) ? ' ' + accMHR.Z_srl_Prov__c:'' + acc.BillingState);


		        streetlav	= (!isEmptyVal(accMHR.z_Progetto__r.Z_Indirizzo__c)? accMHR.z_Progetto__r.Z_Indirizzo__c : '');
		        localLav	= (!isEmptyVal(accMHR.z_Progetto__r.Z_citta__c)? accMHR.z_Progetto__r.Z_citta__c : '')+ (!isEmptyVal(accMHR.z_Progetto__r.Z_CAP__c)? ' ' +  accMHR.z_Progetto__r.Z_CAP__c:'') +
		        								(!isEmptyVal(accMHR.z_Progetto__r.Z_Provincia__c)?' ' + accMHR.z_Progetto__r.Z_Provincia__c:'')+
		        								(!isEmptyVal(accMHR.z_Progetto__r.Z_Nazione__c)?' ' + accMHR.z_Progetto__r.Z_Nazione__c:'');

	        }

		}catch(Exception e){

			SystemMessage.messageError(e);
		}
	}

	boolean isEmptyVal(String val){

		return String.isBlank(val);
	}



	//Rappresenta la dotazione aggiunta all'accordo
	public class Dotazione{

		public String sName					{get; set;}
		public Z_DotazAccordoMHR__c dotaz	{get; set;}

		public Dotazione(Z_DotazAccordoMHR__c dotaz){

			this.dotaz = dotaz;

			String funzName = String.isNotBlank(dotaz.Z_Funzione__c)? dotaz.Z_Funzione__c : '';
			if(mapFunzTransl.containsKey(funzName.toLowerCase()))
				sName = mapFunzTransl.get(funzName.toLowerCase());
		}
	}

	//Rappresenta il contributo aggiunto all'accordo
	public class Contributo{

		public String sData		{get; set;}
		public String sImporto	{get; set;}
		//public String sNote		{get; set;}

		public Z_ContributoMHR__c contrib	{get; set;}

		public Contributo(Z_ContributoMHR__c contrib){

			if(contrib.Z_Data__c!=null){
				txtData = true;
				sData = contrib.Z_Data__c.format();
			}
			if(contrib.Z_Importo__c!=null) {
				txtCoMkt = true;
				txtImporto=true;
				sImporto = Util_Decimal.formatLocalValue(contrib.Z_Importo__c, 2, Util_Decimal.decimalSep);
			}

			this.contrib = contrib;
		}
	}

	//Mappa che contiene le traduzioni dell'elenco di selezione Z_Funzione__c
	static Map<String,String> mapFunzTransl{

		get{
			if(mapFunzTransl==null){
				mapFunzTransl = new Map<String, String>();

				for(PicklistEntry pe: Z_DotazAccordoMHR__c.Z_Funzione__c.getDescribe().getPicklistValues())
					if(pe.isActive())
						mapFunzTransl.put(pe.getValue().toLowerCase(), pe.getLabel());

			}
			return mapFunzTransl;
		}
		set;
	}

}