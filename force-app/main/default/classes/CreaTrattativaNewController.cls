public class CreaTrattativaNewController {

	public static String tipoTo_Campagna= 'Creazione da Campagna';
    String regionUtente;
    public Map<String, String> mdnMap       {get;set;}
    public Map<String, String> mdrMap       {get;set;}
    public List<Z_Abilitazioni_MDN__c> listaBlocchi {get;set;}

    List<Z_MDN__c> mdr;
    List<Z_Abilitazioni_MDN__c> listaAb;

    public Z_Abilitazioni_MDN__c abMDN      {get; set;}
    public LIST<Z_Abilitazione_Profili_MDN__c> AbilitProf;
    public User utente                      {get; set;}
    public List<SelectOption> pickMDN       {get; set;}
    public List<SelectOption> pickMDR       {get; set;}
    public String pickMDNSel                {get; set;}
    public String pickMDRSel                {get; set;}
    //public Opportunity  Trattativa                {get; set;}
	public Trattativa__c  Trattativa        {get; set;}
    public boolean viewAdmin                {get; set;}
    public boolean viewSave                 {get; set;}
    public String MessageErr                {get; set;}
    public boolean viewErr                  {get; set;}
    public boolean viewBlocchi              {get; set;}

    //01/07/2010:ABorsani aggiunto codice sottostante per ricerca progetto
    public String projectId                 {get; set;}
    public boolean tbxProjectIdDisabled     {get; set;}
    public String projectDescription        {get; set;}
    public List<CustomClientiCoinvolti> listCustomCC {get;set;}
    private String selectedProject          {get; set;}
    public boolean disabled                 {get; set;}
    public String projId                    {get; set;}
    private Z_Clienti_Coinvolti__c ccSelected;
    public CustomClientiCoinvolti iqAgg     {get; set;}
    private String whereClause = null;


    Id currUserId = userInfo.getUserId();
    String ruoloAgg = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
    /* 2019-02-11: Per ricerca Progetto */
    String faseRuolo = 'Aggiudicatario';
    String query = 'SELECT Z_Progetto__r.Z_ID_Opportunit__c,Z_Account__c, Z_Progetto__c,Z_Account__r.Name,'+
                        ' Z_Progetto__r.Name, Z_Progetto__r.Z_Stato_dell_Opportunit__c,Z_Utente__c,'+
                        ' Z_Region__c, Z_Ruolo_Cliente__c,Z_Account__r.Z_IDCliente__c,'+
                        ' Z_Progetto__r.Z_Tipo_Lavoro__c,Z_Progetto__r.Z_Numero_Unit__c, '+
                        ' Z_Progetto__r.Z_Indirizzo__c,Z_Progetto__r.Z_CAP__c,Z_Progetto__r.Z_citta__c, '+
                        ' Z_progetto__r.Z_Settore_di_Mercato__c, ' +
                        ' Z_Progetto__r.Z_Provincia__c,Z_Progetto__r.Z_Nazione__c '+
                        ' FROM Z_Clienti_Coinvolti__c '+
                        ' WHERE Z_Utente__c=:currUserId'+
                        ' AND Fase_Ruolo__c = :faseRuolo ';
                        /* 2019-02-11: Per ricerca Progetto
                        ' AND Z_Ruolo_Cliente__c=:ruoloAgg';
                        */

    public static final String msgInvalidProjTratt = Opportunity.Z_Tipo_MDN__c.getDescribe().getLabel()+
    												' NON abilitato all\'associazione con il progetto';

    public static String noSel = '-1';

    //09/05/2017:ABorsani:CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
    public static String    paramMainCont = 'mainContId';

    //19/03/2018:ABorsani:aggiunta per CRM-983:Azione  Creazione TO semplificato su SF1
    public boolean erroreTO {get; set;}
    //

    public CreaTrattativaNewController(ApexPages.StandardController stdController){

        erroreTO 	= false;
        viewAdmin	= false;
        viewSave 	= true;
        viewErr  	= false;
        viewBlocchi	= false;

        Trattativa = (Trattativa__c)stdController.getRecord();

        System.debug('***Ricky qua1');
        if(Trattativa.Id!=null)
            Trattativa=[Select Id, Name, Descrizione__c, Cliente__c, Progetto__c, OwnerId from Trattativa__c where id= :Trattativa.Id limit 1];
        else
            Trattativa.Cliente__c = ApexPages.currentPage().getParameters().get('idCliente');

        disabled= true;
        projId=null;

        listCustomCC = new List<CustomClientiCoinvolti>();
        iqAgg = new CustomClientiCoinvolti(new Z_Clienti_Coinvolti__c(),0);

        //La trattativa sta per essere creata attraverso il cliente o sta per essere
        // associata al progetto
        if(Trattativa.Cliente__c!=null)
            iqAgg.cc.Z_Account__c = Trattativa.Cliente__c;

        system.debug('$$$ iqAgg.cc.Z_Account__c '+iqAgg.cc.Z_Account__c);

        //
        utente = ControlloAbilitazioneProfili.checkUser(userInfo.getUserId());

        regionUtente = ControlloAbilitazioneProfili.checkRegion(utente);
        //

        system.debug('$$$ utente: '+utente);
        system.debug('$$$ regionutente: '+regionUtente);

        //creo una mappa per associare codice alla descrizione dell'mdn
        List<Z_MDN__c> mdn = [Select Z_Codice__c, Name
                                From Z_MDN__c
                                Where RecordTypeId=:Cost.RECORD_TYPE_MDN];
        mdnMap = new Map<String, String>();
        System.debug('***Ricky qua2');
        for(Z_MDN__c curr: mdn)
            mdnMap.put(curr.Z_Codice__c, curr.Name);
        system.debug('$$$ mdnMap: ' +mdnMap);

        mdr = [Select Z_Codice__c, Name
                    From Z_MDN__c
                    Where RecordTypeId=:Cost.RECORD_TYPE_MDR];

        mdrMap = new Map<String, String>();

        for(Z_MDN__c curr: mdr)
            mdrMap.put(curr.Z_Codice__c, curr.Name);

        system.debug('$$$ mdrMap: ' +mdrMap);

        //22/11/2012:ABorsani: aggiunto profilo Z_SUPER USER fra quelli senza filtro
		UserPermission__c skipCS = UserPermission__c.getInstance(UserInfo.getProfileId());
		//if(utente.Profile.Name=='Amministratore del sistema' || utente.Profile.Name=='Z_DCI' ||	utente.Profile.Name=='Z_SUPER USER' || utente.Profile.Name=='system administrator'){
		if(skipCS.GestisciTrattativa__c){
            //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
            listaAb = [Select Z_Region__c,
            				Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
                            Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c,
                            Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id
                    From Z_Abilitazioni_MDN__c
                    where  Z_Attiva__c=true
                    order by Z_MDN__c,Z_ModalitaRecupero__c ];

            system.debug('$$$ listaAb: '+listaAb);
            createMDNPicklist();

            createModRecPickList();

            Map<String,String> mappa = new Map<String,String>();

            for(Z_Abilitazioni_MDN__c x:listaAb){
                if(!mappa.containsKey(x.Z_MDN__c)){
                    pickMDN.add(new SelectOption(x.Z_MDN__c,mdnMap.get(x.Z_MDN__c)));
                    mappa.put(x.Z_MDN__c,x.Z_MDN__c);
                }

            }

         }else{
            /* altrimenti, se l'utente non è amministratore verranno prepopolate le due picklist con soli i valori per cui c'è un record all'interno
               dell'oggetto Abilitazioni MDN legati al profilo dell'utente in esecuzione.
               Se ci sono dei blocchi verrà restituito un messaggio.*/
            System.debug('***Ricky qua3');
            //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
            listaAb = [Select Z_Region__c,
            				Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
                            Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c,
                            Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id,
                            (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c,
                            Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c=:utente.Profile.Name
                            AND Z_Operazione__c='Creazione')
                    From Z_Abilitazioni_MDN__c
                    where Z_Region__c=:regionUtente AND
                    		Z_Attiva__c=true
                    order by Z_MDN__c,Z_ModalitaRecupero__c ];

            system.debug('$$$ listaAb: '+listaAb);

            createMDNPicklist();

            createModRecPickList();

            Map<String,String> mappa = new Map<String,String>();

            if(!listaAb.isEmpty()){

                for(Z_Abilitazioni_MDN__c x:listaAb){
                    if(!x.Abilitazioni_Profili_MDN__r.isEmpty()){
                        if(!mappa.containsKey(x.Z_MDN__c)){
                            pickMDN.add(new SelectOption(x.Z_MDN__c,mdnMap.get(x.Z_MDN__c)));
                            mappa.put(x.Z_MDN__c,x.Z_MDN__c);
                        }
                    }

                }

                listaBlocchi = new List<Z_Abilitazioni_MDN__c>();
                for(Z_Abilitazioni_MDN__c ab: listaAb){
                    if(!ab.Abilitazioni_Profili_MDN__r.isEmpty() && ab.Z_BloccoCreazioneA__c>=date.today() && ab.Z_BloccoCreazioneDa__c<=date.today()){
                        Z_Abilitazioni_MDN__c abilitazione = new Z_Abilitazioni_MDN__c();
                        abilitazione.Z_MDN__c = ab.Z_MDN__c;
                        abilitazione.Z_ModalitaRecupero__c = ab.Z_ModalitaRecupero__c;
                        abilitazione.Z_BloccoCreazioneDa__c = ab.Z_BloccoCreazioneDa__c;
                        abilitazione.Z_BloccoCreazioneA__c = ab.Z_BloccoCreazioneA__c;
                        abilitazione.Z_PermettiAnnoSuccessivo__c = ab.Z_PermettiAnnoSuccessivo__c;
                        listaBlocchi.add(abilitazione);
                    }
                }

                if(!listaBlocchi.isEmpty()){
                    system.debug('$$$ listaBlocchi: '+listaBlocchi);
                    viewBlocchi=true;
                }
                system.debug('$$$ listaAb : '+listaAb);
            }

            System.debug('***Ricky qua4');

            if(listaAb.isEmpty()){

                viewSave=false;
                viewErr =true;

                //22/11/2012:ABorsani: modificata gestione messaggi qualora l'utente non risulti abilitato
                //String message;
                MessageErr= 'Non sei abilitato a creare trattative!';
                SystemMessage.MessageWarning(MessageErr);

                system.debug('$$$ viewErr : '+viewErr);
            }else {
                 viewSave=true;
                 viewErr =false;
            }
        }
    }

    //29/11/2016:ABorsani:aggiunto metodo per uniformità
    void createModRecPickList(){

        pickMDR =  new  List<SelectOption>();
        pickMDR.add(new SelectOption(noSel, '--Seleziona--'));
    }

    //29/11/2016:ABorsani:aggiunto metodo per uniformità
    void createMDNPicklist(){

        pickMDN =  new  List<SelectOption>();
        pickMDN.add(new SelectOption(noSel, '--Seleziona--'));
    }


    //

    //22/03/2016: RRotatori - Creazione metodo di reindirizzazmento quando la navigazione giunge dal
    //Button "Crea Template TO" presente sul Layout Campaign
    public PageReference gotoPage2(){

        Map<String,String> mapParams = ApexPages.currentPage().getParameters();

        String paramUrl     = mapParams.get('skip');
        String nameCampaign = mapParams.get('nomecamp');
        String idCampaign   = mapParams.get('idcamp');
        String nameAccount  = mapParams.get('accountname');
        String idMembroCamp = mapParams.get('idmember');
        String idAccount    = mapParams.get('idaccount');
        String contattoId   = mapParams.get('idcontact');
        String idMainCont   = mapParams.get(paramMainCont);

		List<Campaign> listCampagna = UtilTrattativa.getCampagna(idCampaign);

		if(paramUrl=='2'){  // Rotatori: navigazione dal Record del Membro campagna

        	Campaign camp = listCampagna[0];

        	//08/02/2018:ABorsani:sostituita con metodo
            List<Trattativa__c> listTemplateTO  = UtilTrattativa.getTemplateTO(camp.Template_Promo_TO__c);
            //

            Trattativa__c templateTO = listTemplateTO[0];

            //19/03/2018:ABorsani:spostata query per uniformità
			//						CRM-983: Azione  Creazione TO semplificato su SF1
            List<Z_Righe_MDN__c> righeTemplateTO    =   UtilTrattativa.getRigheTemplateTo(templateTO);
            //

            List<Z_Righe_MDN__c> listRigheMDN       =   new List<Z_Righe_MDN__c>();

            if(!listTemplateTO.isEmpty()){

                PageReference pageRef2;
                Savepoint sp;
                try{

                	sp = Database.setSavepoint();

	                //19/03/2018:ABorsani:spostata query per uniformità
					//						CRM-983: Azione  Creazione TO semplificato su SF1
		            Trattativa = UtilTrattativa.creaTrattativaDaTemplate(templateTO, camp, idAccount, nameAccount, CreaTrattativaNewController.tipoTo_Campagna);
		            //
	                insert Trattativa;
	                System.debug('***Trattativa '+Trattativa);

	                //19/03/2018:ABorsani:uniformato per CRM-983: Azione Creazione TO semplificato su SF1
		            UtilTrattativa.generaGGTrattativa(templateTo, Trattativa);
		            //

	                integer countRigaMDN    =   0;
	                if(!righeTemplateTO.isEmpty()){
	                    Z_Righe_MDN__c righeMDN;
	                    for(Z_Righe_MDN__c rr   :   righeTemplateTO){

	                        countRigaMDN++;


	                        righeMDN = UtilTrattativa.preparaRiga(Trattativa, rr, countRigaMDN);
	                        //

	                        listRigheMDN.add(righeMDN);
	                    }
	                    countRigaMDN = 0;
	                    insert listRigheMDN;
	                }

	                pageRef2  = new PageReference('/apex/mdn11?idTrattativa='+Trattativa.Id+'&idmembercamp='+idMembroCamp+'&skip='+paramUrl);
	                pageRef2.setRedirect(true);

                }catch(Exception e){

                	erroreTO = true;

                	if(sp!=null)
                		Database.rollback(sp);

                	systemMessage.messageError(e);
                }

                return pageRef2;
            }
            else
				return null;
        } else
          return null;
    }




    public class CustomClientiCoinvolti{

        public boolean selected {get;set;}
        public integer index {get;set;}
        public Z_Clienti_Coinvolti__c cc {get;set;}

        public CustomClientiCoinvolti(Z_Clienti_Coinvolti__c cc,integer index){
            this.cc=cc;
            this.index = index;
        }
    }
}