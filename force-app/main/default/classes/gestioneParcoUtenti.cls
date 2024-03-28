/**
*   Autore:         Alberto Franzini
*   Data creazione:
*   Descrizione:    Gestisce lo spostamento del parco clienti
*
*   Classe di test: Test_Gestione_Parco_New (Old) Test_Gestione_Parco_New_2
**/
public class  gestioneParcoUtenti {

    public Boolean              isRMoSEGoDIY { get; set; }
    public Boolean              isDIY { get; set; }
    public Boolean              isNotFTC { get; set; }
    public Boolean              isNotFTCDest { get; set; }
    public Boolean              isRagSoc { get; set; }
    public Boolean              isFindCli { get; set; }
    public Boolean              isNotCliActive { get; set; }
    public Boolean              isSelectedFtc { get; set; }
    public Boolean              isSelectedFtcDest { get; set; }
    public Boolean              isChangeFtc { get; set; }
    public Boolean              isTrattDim { get; set; }
    public Boolean              isTrattChDim { get; set; }
    public Boolean              isPrgDim { get; set; }
    public Boolean              isFindCliVerifiche { get; set; }
    public Boolean              isFindCliTeamVerifiche { get; set; }
    public Boolean              isFindTrattativeVerifiche { get; set; }
    public Boolean              isFindTrattativeChiuseVerifiche { get; set; }
    public Boolean              isFindTrattTeamVendVerifiche { get; set; }
    public Boolean              isFindProgettiVerifiche { get; set; }
    public Boolean              isFindPrgCoinvTeamVerifiche { get; set; }
    public Boolean              isFindVerifiche { get; set; }
    public Boolean              isCliV { get; set; }
    public Boolean              isCliTeamV { get; set; }
    public Boolean              isTrattV { get; set; }
    public Boolean              isTrattTeamVendV { get; set; }
    public Boolean              isPrgV { get; set; }
    public Boolean              isPrgCoinvV { get; set; }
    public Boolean              isPrgTeamAzV { get; set; }
    public Boolean              isVerifiche { get; set; }
    public Boolean              isRuoloKap { get; set; }
    public String               pageRegion_FTC {get; set;}
    public String               pageFTC_Region {get; set;}
    public String               pageFTC_FTC {get; set;}
    public String               pageVerificaTitolare {get; set;}
    public String               pageDimissionario {get; set;} 
    public String               pageAggTrattative {get; set;} 
    public String               pageAggProgetti {get; set;}
    public String               pageAggCliCoinv {get; set;}
    public String               pageAggTeamAz {get; set;}
    public String               pageBack {get; set;}
    public String               showFilterTratt {get; set;}
    public String               selectedRegion {get; set;}
    public String               selectedFTC {get; set;} 
    public String               selectedFTCDest {get; set;}
    public String               selectedFTCDim {get; set;}
    public String               info {get; set;}
    public String               infoMSG {get; set;}
    public String               region {get; set;}
    public String               ftc_titolare {get; set;}
    public String               title_dim {get; set;}
    public User                 userRM {get; set;}
    public User                 userFTC {get; set;}
    public List<SelectOption>   lRegion {get; set;}
    public List<SelectOption>   selFtc {get; set;}
    public List<SelectOption>   selFtcDim {get; set;}
    public List<SelectOption>   selFtcDest {get; set;}
    public String               ragSociale {get; set;}
    public String               macrocategoria {get; set;}
    public String               city {get; set;}
    public String               prov {get; set;}
    public String               CAP {get; set;} //BICSWT-334 aggiunto CAP
    public String               m {get; set;}
    public String               msg {get; set;}
    public String               msgType {get; set;}
    public String               messV {get; set;}
    public List<Account>        clientiTrovati{get; set;}
    public List<Account>        firstClientiTrovati{get; set;}
    public List<CustomAccount>  customClientiTrovati{get; set;}
    public List<CustomAccount>  customClientiSelezionati{get; set;}
    public List<CustomAccount>  customClientiCancellati{get; set;}
    public List<CustomAccount>  customClientiSelezionatiBis{get; set;}
    public List<CustomVerifiche>  customNumVerifiche{get; set;}
    //public List<Z_Gestione_Parco_Clienti__c>    gestioneParcoClienti{get; set;}
    public List<CustomTrattative>  customTrattativeTrovate{get; set;}
    public List<CustomTrattative>  customTrattativeTrovateXAnno{get; set;}
    public List<Opportunity>    trattativeToSave{get; set;}
    public List<CustomTrattative>  customTrattativeNotToSave{get; set;}
    public List<Opportunity>    trattativeTrovate{get; set;}
    public List<CustomProgetti>  customProgettiTrovati{get; set;}
    public List<Z_Progetto__c>    progettiToSave{get; set;}
    public List<CustomProgetti>  customProgettiNotToSave{get; set;}
    public List<Z_Progetto__c>    progettiTrovati{get; set;}
    public List<Z_Team_Azione__c>    teamAzTrovati{get; set;}
    public List<AccountTeamMember> lTmemb{get; set;}
    public List<OpportunityTeamMember> lOppTmemb{get; set;}
    public List<Z_Clienti_Coinvolti__c> lCliCoinv{get; set;}
    public List<Z_Team_Azione__c> lTAz{get; set;}
    public List<Z_Team_Azione__c> teamAzToDel{get; set;}
    public List<Z_Team_Azione__c> teamAzToSave{get; set;}
    public List<Z_Clienti_Coinvolti__c> clCoinvTrovati{get; set;}
    public List<CustomClientiCoinvolti> customClCoinvTrovati{get; set;}
    public List<Z_Clienti_Coinvolti__c> clCoinvToSave{get; set;}
    public List<CustomTeamAzione> customTeamAzTrovati{get; set;}
    public List<CustomTeamAzione> customTeamAzNotToDel{get; set;}
    public List<CustomTeamAzione> customTeamAzNotToSave{get; set;}
    public List<CustomClientiCoinvolti> customClCoinvNotToSave{get; set;}
    public list<SelectOption> listMacrocat {get; set;}
    public Boolean              riassegnaTutteTrattative{get; set;}
    public Boolean              riassegnaTrattCliSel{get; set;}
    public Boolean              riassegnaTuttiProgetti{get; set;}
    public Boolean              riassegnaPrgCliSel{get; set;}
    public Boolean              riassegnaTeamCli{get; set;}
    public Boolean              eliminaTeamCli{get; set;}
    public Boolean              riassegnaTeamVendite{get; set;}
    public Boolean              aggiungiTeamVendite{get; set;}
    public Boolean              eliminaTeamVendite{get; set;}
    public List<Account>        accSel{get; set;}
    public List<String>         lAccName{get; set;}
    public String               accSelBatch{get; set;}
    public String               inputCheckName{get; set;}
    
           String               user_role;
           String               userArea;
    public String               queryCli;
    public String               queryTratt;
    public String               queryPrg;
    public String               queryCCl;
    public Set<String>          SetId;
    public Map<String, User>  userIdByFtcCode;
    
    public boolean              showPrevAcc {get;set;}    
    public boolean              showNextAcc {get;set;}
    public boolean              showFilterTr {get;set;}    
    public integer              currPositionAcc;    
    public String               prevNextAcc {get;set;}
    public String               accFilter{get;set;}
    public integer              tableSize {get;set;}
    public integer              accSize; 
    
    public boolean              aggTeamVend {get;set;}
    public boolean              aggTeamCli {get;set;}
    public boolean              existTeamCli {get;set;}
    public boolean              existTeamVend {get;set;}
    public Integer              numAcc {get;set;}
    public Integer              numAccTM {get;set;}
    public Integer              numPrg {get;set;}
    public Integer              numPrgCC {get;set;}
    public Integer              numPrgTAz {get;set;}
    public Integer              numTratt {get;set;}
    public Integer              numTrattCh {get;set;}
    public Integer              numTeamVendTratt {get;set;}
    public String               forTest {get;set;}
    public String               annoDal {get;set;}
    public String               annoAl {get;set;}
    public List<SelectOption>   selAnnoDal {get; set;}
    public List<SelectOption>   selAnnoAl {get; set;}
    public String               cliTrattCh {get;set;}

    public List<CustomNewTrattative>  customNewTrattativeTrovate{get; set;} // BICSWT-334
    public Map<String,String> fasePicklist{get;set;}
    public Map<String,String> tipoPicklist{get;set;}
    public Map<String,String> modalitaPicklist{get;set;}
    public List<Trattativa__c>    trattativeNewToSave{get; set;}
    public List<CustomNewTrattative>  customNewTrattativeNotToSave{get; set;}
    public String exceptionMessage{get; set;}
    public String exceptionTitle{get; set;}


    public gestioneParcoUtenti() {
    
        try {
            initMacrocat();
            
            User u = [SELECT Name, UserRole.Name, Z_Area__c FROM User WHERE Id = :UserInfo.getUserId() ];
            userArea = u.Z_Area__c;
            user_role = u.UserRole.Name;
            info = user_role +' - '+ u.Name;
            // Roberto 15/06/2018
            // isRMoSEGoDIY = (user_role.startsWith('RM') && !user_role.endsWith(Cost.RUOLO_KAP)) || user_role.startsWith('SEG') || 
            // user_role.startsWith('CIT') || user_role == 'DIY' || user_role == 'DCI' || user_role == 'DSI';
            isRMoSEGoDIY =  user_role.startsWith(cost.RUOLO_RVM) ||
                            user_role.startsWith(cost.RUOLO_SEG) ||
                            user_role.startsWith(cost.RUOLO_CIT) ||
                            user_role.startsWith(cost.RUOLO_COO) || //17/02/2021
                            user_role == cost.RUOLO_DIY ||
                            user_role == cost.RUOLO_DCI ||
                            user_role == cost.RUOLO_DSI;

            exceptionMessage  ='';
            exceptionTitle = '';
            isNotFTC = true;
            isNotFTCDest = true;
            isRagSoc = false;
            isFindCli = false;
            isDIY = false;
            isNotCliActive = false;
            isSelectedFtc = false;
            isSelectedFtcDest = false;
            isChangeFtc = false;
            isTrattDim = false;
            isTrattChDim = false;
            isPrgDim = false;
            selectedRegion = null;
            selectedFTC = null;
            selectedFTCDest = null;
            selectedFTCDim = null;
            aggTeamVend = false;
            aggTeamCli = false;
            isFindCliVerifiche = false;
            isFindCliTeamVerifiche = false;
            isFindTrattativeVerifiche = false;
            isFindTrattativeChiuseVerifiche = false;
            isFindTrattTeamVendVerifiche = false;
            isFindProgettiVerifiche = false;
            isFindPrgCoinvTeamVerifiche = false;
            isCliV = false;
            isCliTeamV = false;
            isTrattV = false;           
            isTrattTeamVendV = false;
            isPrgV = false;
            isPrgCoinvV = false;
            isPrgTeamAzV = false;
            isRuoloKap = false;
            infoMSG = 'Selezionare l\'area e una delle funzionalità seguenti cliccando sul pulsante corrispondente.';
            if (user_role == Cost.RUOLO_DIY || user_role.endsWith(Cost.RUOLO_DIY)) {
                region = 'Area DIY';
                isDIY = true;   
            } else if (user_role.startsWith(Cost.RUOLO_KAM) || user_role.startsWith(Cost.RUOLO_KAU) || user_role == Cost.RUOLO_SEG_PR){ 
            // Gli utenti KAP devono poter vedere tutte le region escluse le DIY
                isRuoloKap = true;
                isNotFTC = true;
                region='Tutte le Aree';  
                // Roberto 15/06/2018
                //if (user_role.startsWith(Cost.RUOLO_FTC) || user_role.startsWith(Cost.RUOLO_RM)) {
                if (user_role.startsWith(Cost.RUOLO_FTC) || user_role.startsWith(Cost.RUOLO_RVM)) {
                    isNotFTC = false;
                    ftc_titolare = u.Name;   
                }         
            } else if (user_role == Cost.RUOLO_DCI || user_role == Cost.RUOLO_DSI) {
                region='Tutte le Aree';
            } else if (user_role.startsWith(Cost.RUOLO_FTC) || user_role.startsWith(Cost.RUOLO_COO)) {

                //17/02/2021
                //isNotFTC = false;
                isNotFTC = user_role.startsWith(Cost.RUOLO_COO);
                //

                //17/02/2021
                //isNotFTCDest = false;
                isNotFTCDest = user_role.startsWith(Cost.RUOLO_COO);
                //

                infoMSG = 'Selezionare una delle funzionalità seguenti cliccando sul pulsante corrispondente.';           
                // Roberto 13/06/2018
                //region = 'Area ' + user_role.substring( user_role.length() - 2 );
                region = 'Area ' + ( user_role.length() > 9 ? user_role.substring( user_role.length() - 5,user_role.length() - 3 ) : user_role.substring( user_role.length() - 2 ));
                ftc_titolare = u.Name;
            }
            lRegion = getElencoRegion();
            
            tableSize = 5;           
            currPositionAcc = 0;                        
            accFilter='Tutto'; // All'inizio carico i primi 5 acc di 'Tutto'
            
            customClientiSelezionati = new List <CustomAccount>();
            customClientiCancellati = new List <CustomAccount>();
            SetId = new Set<String>();
            userIdByFtcCode = new Map<String, User>();
            List<User> usersForFtcCode = [SELECT Id, Z_Cod_FTC_RM__c FROM User WHERE Z_Cod_FTC_RM__c != NULL];
            for(User us: usersForFtcCode){
                userIdByFtcCode.put(us.Z_Cod_FTC_RM__c, us);
            }


            getFaseList();
            getTipoList();
            getModalitaList();

        } catch (Exception e) {
            SystemMessage.controllerError('gestioneParcoUtenti', e);
        }    
    }

    void initMacrocat() {
         listMacrocat = new list<SelectOption>() ;
         
         for (schema.PicklistEntry pe: account.Z_Macrocat__c.getDescribe().getPicklistValues()) {
            if (pe.isActive() ) {
                listMacrocat.add(new SelectOption( pe.getvalue(), pe.getLabel() ));
            } 
         }
         listMacrocat.add(0,new SelectOption( '-1', 'NESSUNO' ));
         macrocategoria = '-1';
    }
    
    public PageReference pageRegion_FTC()
    {
        // Ricavo gli FTC selezionabili
        List<User> lFtc = new List<User>();
        List<UserRole> uRoleFtcList = [SELECT Id FROM UserRole WHERE Name LIKE 'FTC%' OR Name LIKE 'COO%'];
        List<UserRole> ruoloKAPId = [SELECT Name, Id FROM UserRole WHERE Name LIKE :cost.RUOLO_KAM_PR OR NAME LIKE :cost.RUOLO_KAU_PR];
        if(isNotFTC) {
            System.debug('in isNotFTC: '+isNotFTC);
            if (isRuoloKap) {
                System.debug('in isRuoloKap: '+isRuoloKap);
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User
                        WHERE Z_Cod_FTC_RM__c != NULL AND IsActive = TRUE AND Z_Dimissionario__c = FALSE
                        AND UserRoleId IN :ruoloKAPId
                        ORDER BY Z_Cod_FTC_RM__c,Name];
            } else {
               // Roberto 15/06/2018
               // lFtc = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
               //         and Z_Cod_FTC_RM__c != null and IsActive = true and Z_Dimissionario__c = false and UserRoleId IN :uRoleFtcList Order By Z_Cod_FTC_RM__c,Name];
               lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                          AND Z_Cod_FTC_RM__c != NULL AND IsActive = TRUE AND Z_Dimissionario__c = FALSE
                          AND UserRoleId IN :uRoleFtcList ORDER BY Z_Cod_FTC_RM__c,Name];
            }
        } else {
            System.debug('in NOT isNotFTC, ftc_titolare: '+ftc_titolare);
            if (isRuoloKap) {
                System.debug('in isRuoloKap2: '+isRuoloKap);
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User
                        WHERE Name = :ftc_titolare AND IsActive = TRUE AND Z_Dimissionario__c = FALSE
                        AND UserRoleId IN :ruoloKAPId];
            } else {
                // Roberto 16/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
                //        and Name = :ftc_titolare and IsActive = true and Z_Dimissionario__c = false and UserRoleId IN :uRoleFtcList];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Name = :ftc_titolare AND IsActive = TRUE AND Z_Dimissionario__c = FALSE
                        AND UserRoleId IN :uRoleFtcList];
            }
        }

        // Qui vedo solo gli FTC ATTIVI e NON DIMISSIONARI
        selFtc = new List<SelectOption>();
        for(User u : lFtc)
            selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));

        // Ricavo l'RM corrispondente alla Region
        // Roberto 18/06/2018
        // String rmName = 'RM-'+selectedRegion;
        String rmName = cost.RVM_STARTS_WITH + selectedRegion;
        String rmRuolo = [SELECT Id FROM UserRole WHERE Name LIKE :rmName].Id;
        userRM = new User();
        // Roberto 15/06/2018 
        //userRM = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
        //          and UserRoleId = :rmRuolo ];
        userRM = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                  AND UserRoleId = :rmRuolo ];
        System.debug('§§§userRM: '+userRM);
        pageRegion_FTC = '/apex/cambioParcoRegionFTC';
        return (new PageReference(pageRegion_FTC));
    }
    
    public PageReference pageFTC_Region()
    {
        // Ricavo gli FTC selezionabili
        List<User> lFtc = new List<User>();
        List<UserRole> uRoleFtcList = [SELECT Id FROM UserRole WHERE Name LIKE 'FTC%' OR Name LIKE 'COO%'];
        List<UserRole> ruoloKAPId = [SELECT Name, Id FROM UserRole WHERE Name LIKE :cost.RUOLO_KAM_PR OR NAME LIKE :cost.RUOLO_KAU_PR];
        // Ho tolto 'and IsActive = true and Z_Dimissionario__c = false'
        if(isNotFTC) {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Z_Cod_FTC_RM__c != NULL
                        AND UserRoleId IN :ruoloKAPId
                        ORDER BY Z_Cod_FTC_RM__c,Name];
            } else {
                // Roberto 15/06/2018
                // lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Z_Cod_FTC_RM__c != null and UserRoleId IN :uRoleFtcList Order By Z_Cod_FTC_RM__c,Name];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Z_Cod_FTC_RM__c != NULL AND UserRoleId IN :uRoleFtcList ORDER BY Z_Cod_FTC_RM__c,Name];
            }
        } else {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Name = :ftc_titolare
                        AND UserRoleId IN :ruoloKAPId];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Name = :ftc_titolare and UserRoleId IN :uRoleFtcList];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Name = :ftc_titolare
                        AND UserRoleId IN :uRoleFtcList];
            }
        }

        // Qui vedo anche gli FTC DIMISSIONARI e/non ATTIVI
        selFtc = new List<SelectOption>();
        for(User u : lFtc) {
            if(u.Z_Dimissionario__c && u.IsActive) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D)'));
            } else if(!u.IsActive && !u.Z_Dimissionario__c) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (NA)'));
            } else if(!u.IsActive && u.Z_Dimissionario__c) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D-NA)'));
            } else {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));
            }
        }
        
        // Ricavo l'RM corrispondente alla Region
        // Roberto 18/06/2018   
        // String rmName = 'RM-'+selectedRegion;
        String rmName = cost.RVM_STARTS_WITH + selectedRegion;
        String rmRuolo = [SELECT Id FROM UserRole WHERE Name LIKE :rmName].Id;
        userRM = new User();
        // Roberto 15/06/2018
        //userRM = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
        //          and UserRoleId = :rmRuolo ];
        userRM = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                  AND UserRoleId = :rmRuolo ];
                  
        pageFTC_Region = '/apex/cambioParcoFTCRegion';        
        return (new PageReference(pageFTC_Region));
    }
    
    public PageReference pageFTC_FTC()
    {
        // Ricavo gli FTC Titolari selezionabili
        List<User> lFtc = new List<User>();
        List<UserRole> uRoleFtcList = [SELECT Id FROM UserRole WHERE Name LIKE 'FTC%' OR Name LIKE 'COO%'];
        List<UserRole> ruoloKAPId = [SELECT Name, Id FROM UserRole WHERE Name LIKE :cost.RUOLO_KAU_PR OR NAME LIKE :cost.RUOLO_KAM_PR];
        // Ho tolto 'and IsActive = true and Z_Dimissionario__c = false'
        if(isNotFTC) {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Z_Cod_FTC_RM__c != NULL
                        AND UserRoleId IN :ruoloKAPId
                        ORDER BY Z_Cod_FTC_RM__c,Name];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Z_Cod_FTC_RM__c != null and UserRoleId IN :uRoleFtcList Order By Z_Cod_FTC_RM__c,Name];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Z_Cod_FTC_RM__c != NULL AND UserRoleId IN :uRoleFtcList ORDER BY Z_Cod_FTC_RM__c,Name];
            }
        } else {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Name = :ftc_titolare
                        AND UserRoleId IN :ruoloKAPId];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Name = :ftc_titolare and UserRoleId IN :uRoleFtcList];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Name = :ftc_titolare AND UserRoleId IN :uRoleFtcList];
            }
        }               

        // Qui vedo anche gli FTC Sorgente DIMISSIONARI e/non ATTIVI
        selFtc = new List<SelectOption>();
        for(User u : lFtc) {
            if(u.Z_Dimissionario__c && u.IsActive) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D)'));
            } else if(!u.IsActive && !u.Z_Dimissionario__c) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (NA)'));
            } else if(!u.IsActive && u.Z_Dimissionario__c) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D-NA)'));
            } else {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));
            }
        }
        
        // Ricavo l'RM corrispondente alla Region
        // Roberto 18/06/2018
        // String rmName = 'RM-'+selectedRegion;
        String rmName = cost.RVM_STARTS_WITH + selectedRegion;
        String rmRuolo = [SELECT Id FROM UserRole WHERE Name LIKE :rmName].Id;
        userRM = new User();
        // Roberto 15/06/2018
        //userRM = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
        //          and UserRoleId = :rmRuolo ];
        userRM = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                  AND UserRoleId = :rmRuolo ];
        // Ricavo gli FTC Destinatari selezionabili (solo quelli ATTIVI e NON DIMISSIONARI)
        List<User> lFtcDest = new List<User>();
        if(isNotFTCDest) {
            // Roberto 15/06/2018
            //lFtcDest = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
            //        and Z_Cod_FTC_RM__c != null and IsActive = true and Z_Dimissionario__c = false and UserRoleId IN :uRoleFtcList Order By Z_Cod_FTC_RM__c,Name];
            lFtcDest = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                    AND Z_Cod_FTC_RM__c != NULL AND IsActive = TRUE AND Z_Dimissionario__c = FALSE AND UserRoleId IN :uRoleFtcList ORDER BY Z_Cod_FTC_RM__c,Name];
        } else {
            // Roberto 15/06/2018
            //FtcDest = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
            //        and Name = :ftc_titolare and IsActive = true and Z_Dimissionario__c = false and UserRoleId IN :uRoleFtcList];
            lFtcDest = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                    AND Name = :ftc_titolare AND IsActive = TRUE AND Z_Dimissionario__c = FALSE AND UserRoleId IN :uRoleFtcList];
        }
        selFtcDest = new List<SelectOption>();
        for(User u : lFtcDest)
            selFtcDest.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));
                
        pageFTC_FTC = '/apex/cambioParcoFTCFTC';
        return (new PageReference(pageFTC_FTC));
    }

    public PageReference pageDimissionario()
    {
        // Ricavo gli FTC selezionabili
        List<User> lFtc = new List<User>();
        List<UserRole> uRoleFtcList = [SELECT Id FROM UserRole WHERE Name LIKE 'FTC%' OR Name LIKE 'COO%'];
        List<UserRole> ruoloKAPId = [SELECT Name, Id FROM UserRole WHERE Name LIKE :cost.RUOLO_KAM_PR OR NAME LIKE :cost.RUOLO_KAU_PR];
        // Tolgo 'and Z_Dimissionario__c = false' e 'and IsActive = true' da tutte le query e seleziono sotto in base a Dim o Dest
        if(isNotFTC) {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Z_Cod_FTC_RM__c != NULL
                        AND UserRoleId IN :ruoloKAPId
                        ORDER BY Z_Cod_FTC_RM__c,Name];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Z_Cod_FTC_RM__c != null and UserRoleId IN :uRoleFtcList Order By Z_Cod_FTC_RM__c,Name];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Z_Cod_FTC_RM__c != NULL AND UserRoleId IN :uRoleFtcList ORDER BY Z_Cod_FTC_RM__c,Name];
            }
        } else {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Name = :ftc_titolare
                        AND UserRoleId IN :ruoloKAPId];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Name = :ftc_titolare and UserRoleId IN :uRoleFtcList];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Name = :ftc_titolare AND UserRoleId IN :uRoleFtcList];
            }
        }

        // Tra gli FTC DIMISSIONARI vedrò anche quelli ATTIVI che non lo sono
        selFtcDim = new List<SelectOption>();
        /*for(User u : lFtc)
            if(u.Z_Dimissionario__c)
                selFtcDim.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D)'));    
        */
        for(User u : lFtc) {
            if(u.Z_Dimissionario__c && u.IsActive) {
                selFtcDim.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D)'));
            } else if(!u.IsActive && !u.Z_Dimissionario__c) {
                selFtcDim.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (NA)'));
            } else if(!u.IsActive && u.Z_Dimissionario__c) {
                selFtcDim.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D-NA)'));
            } else {
                selFtcDim.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));
            }
        }
                   
        // Tra i Destinatari vedrò solo gli FTC ATTIVI e NON DIMISSIONARI
        selFtc = new List<SelectOption>();
        for(User u : lFtc)
            if(!u.Z_Dimissionario__c && u.IsActive)
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));

        // Ricavo l'RM corrispondente alla Region
        // Roberto 18/06/2018
        // String rmName = 'RM-'+selectedRegion;
        String rmName = cost.RVM_STARTS_WITH + selectedRegion;
        String rmRuolo = [SELECT Id FROM UserRole WHERE Name LIKE :rmName].Id;
        userRM = new User();
        // Roberto 15/06/2018
        // userRM = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
        //           and UserRoleId = :rmRuolo ];
        userRM = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                  AND UserRoleId = :rmRuolo ];

        // Imposto i flag di default
        riassegnaTuttiProgetti = true;
        riassegnaTutteTrattative = true;
        riassegnaTeamVendite = true;
        riassegnaTeamCli = true;
        riassegnaTrattCliSel = false;
        riassegnaPrgCliSel = false;
        eliminaTeamVendite = false;
        eliminaTeamCli = false;
        aggiungiTeamVendite = false;
        
        pageDimissionario = '/apex/cambioTitolaritaDimissionario';
        return (new PageReference(pageDimissionario));
    }

    public PageReference pageVerifiche()
    {
        // Ricavo gli FTC Titolari selezionabili
        List<User> lFtc = new List<User>();
        List<UserRole> uRoleFtcList = [SELECT Id FROM UserRole WHERE Name LIKE 'FTC%' OR Name LIKE 'COO%'];
        List<UserRole> ruoloKAPId = [SELECT Name, Id FROM UserRole WHERE Name LIKE :cost.RUOLO_KAU_PR OR NAME LIKE :cost.RUOLO_KAM_PR];
        // Ho tolto 'and IsActive = true and Z_Dimissionario__c = false'
        if(isNotFTC) {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Z_Cod_FTC_RM__c != NULL
                        AND UserRoleId IN :ruoloKAPId
                        ORDER BY Z_Cod_FTC_RM__c,Name];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Z_Cod_FTC_RM__c != null and UserRoleId IN :uRoleFtcList Order By Z_Cod_FTC_RM__c,Name];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Z_Cod_FTC_RM__c != NULL AND UserRoleId IN :uRoleFtcList ORDER BY Z_Cod_FTC_RM__c,Name];
            }
        } else {
            if (isRuoloKap) {
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User
                        WHERE Name = :ftc_titolare
                        AND UserRoleId IN :ruoloKAPId];
            } else {
                // Roberto 15/06/2018
                //lFtc = [Select Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive From User where Z_Region_Utente__c = :selectedRegion
                //        and Name = :ftc_titolare and UserRoleId IN :uRoleFtcList];
                lFtc = [SELECT Id, Z_Cod_FTC_RM__c, Name, Z_Dimissionario__c, IsActive FROM User WHERE Z_Area__c = :selectedRegion
                        AND Name = :ftc_titolare AND UserRoleId IN :uRoleFtcList];
            }
        }
        
        // Qui vedo anche gli FTC DIMISSIONARI e/non ATTIVI
        selFtc = new List<SelectOption>();
        for(User u : lFtc) {
            if(u.Z_Dimissionario__c && u.IsActive) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D)'));
            } else if(!u.IsActive && !u.Z_Dimissionario__c) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (NA)'));
            } else if(!u.IsActive && u.Z_Dimissionario__c) {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name+' - (D-NA)'));
            } else {
                selFtc.add(new SelectOption(u.Z_Cod_FTC_RM__c+' - '+u.Name,u.Z_Cod_FTC_RM__c+' - '+u.Name));
            }
        }
        
        // Ricavo l'RM corrispondente alla Region
        // Roberto 18/06/2018
        //String rmName = 'RM-'+selectedRegion;
        String rmName = cost.RVM_STARTS_WITH + selectedRegion;
        String rmRuolo = [SELECT Id FROM UserRole WHERE Name LIKE :rmName].Id;
        userRM = new User();
        // Roberto 15/06/2018
        //userRM = [Select Id, Z_Cod_FTC_RM__c, Name From User where Z_Region_Utente__c = :selectedRegion
        //          and UserRoleId = :rmRuolo ]; 
        userRM = [SELECT Id, Z_Cod_FTC_RM__c, Name FROM User WHERE Z_Area__c = :selectedRegion
                  AND UserRoleId = :rmRuolo ];
        
        resetVerifiche();  
        pageVerificaTitolare = '/apex/verificaTitolare';
        return (new PageReference(pageVerificaTitolare));          
                        
    }

    // PICKLIST SELEZIONE Region  
    public List<SelectOption> getElencoRegion(){
        List<SelectOption> options = new List<SelectOption>();
        /*if (user_role == Cost.RUOLO_DIY || user_role.endsWith(Cost.RUOLO_DIY))
        {
            options.add(new SelectOption('DIY','DIY'));
            options.add(new SelectOption('DIY-AreaCentroNord','DIY-AreaCentroNord'));
            options.add(new SelectOption('DIY-AreaCentroSud','DIY-AreaCentroSud'));
            options.add(new SelectOption('DIY-AreaNordEst','DIY-AreaNordEst'));
            options.add(new SelectOption('DIY-AreaNordOvest','DIY-AreaNordOvest'));
            options.add(new SelectOption('DIY-AreaSardegna','DIY-AreaSardegna'));
            options.add(new SelectOption('DIY-AreaSudSicilia','DIY-AreaSudSicilia'));
        } else */
        if (isRuoloKap){
            options.add(new SelectOption('M1','M1'));
            options.add(new SelectOption('M2','M2'));
            options.add(new SelectOption('M3','M3'));
            options.add(new SelectOption('M4','M4'));
            /*options.add(new SelectOption('R01','R01'));
            options.add(new SelectOption('R02','R02'));
            options.add(new SelectOption('R31','R31'));
            options.add(new SelectOption('R32','R32'));
            options.add(new SelectOption('R05','R05'));
            options.add(new SelectOption('R06','R06'));
            options.add(new SelectOption('R08','R08'));
            options.add(new SelectOption('R09','R09'));
            options.add(new SelectOption('R14','R14'));
            options.add(new SelectOption('R15','R15'));*/
        } else if (user_role == Cost.RUOLO_DCI || user_role == Cost.RUOLO_DSI){
            options.add(new SelectOption('M1','M1'));
            options.add(new SelectOption('M2','M2'));
            options.add(new SelectOption('M3','M3'));
            options.add(new SelectOption('M4','M4'));
            /*options.add(new SelectOption('R01','R01'));
            options.add(new SelectOption('R02','R02'));
            options.add(new SelectOption('R31','R31'));
            options.add(new SelectOption('R32','R32'));
            options.add(new SelectOption('R05','R05'));
            options.add(new SelectOption('R06','R06'));
            options.add(new SelectOption('R08','R08'));
            options.add(new SelectOption('R09','R09'));
            options.add(new SelectOption('R14','R14'));
            options.add(new SelectOption('R15','R15'));*/
            /*options.add(new SelectOption('DIY','DIY'));
            options.add(new SelectOption('DIY-AreaCentroNord','DIY-AreaCentroNord'));
            options.add(new SelectOption('DIY-AreaCentroSud','DIY-AreaCentroSud'));
            options.add(new SelectOption('DIY-AreaNordEst','DIY-AreaNordEst'));
            options.add(new SelectOption('DIY-AreaNordOvest','DIY-AreaNordOvest'));
            options.add(new SelectOption('DIY-AreaSardegna','DIY-AreaSardegna'));
            options.add(new SelectOption('DIY-AreaSudSicilia','DIY-AreaSudSicilia'));*/      
        //} else if (user_role.startsWith(Cost.RUOLO_FTC))
        } else{
            //String reg = 'R' + user_role.substring( user_role.length() - 2 );
            //String reg;
            //if (user_role.length() > 9 ) {
            //  reg = user_role.substring( user_role.length() - 5,user_role.length() - 3 );
            //} else {
            //  reg = user_role.substring( user_role.length() - 2 );
            //}
            //EScudo, 02/07/2018 fixed error for roles like 'FTC-MKT-M1'
            //String reg = user_role.length() > 9 ? user_role.substring( user_role.length() - 5,user_role.length() - 3 ) : user_role.substring( user_role.length() - 2 );
            //options.add(new SelectOption(reg,reg));
            if(cost.VERTICAL_ROLES.contains(userArea)){
                options.add(new SelectOption('M1','M1'));
                options.add(new SelectOption('M2','M2'));
                options.add(new SelectOption('M3','M3'));
                options.add(new SelectOption('M4','M4'));
                /*options.add(new SelectOption('RE','RE'));
                options.add(new SelectOption('GI','GI'));
                options.add(new SelectOption('IN','IN'));
                options.add(new SelectOption('PR','M4'));*/
            }
            else
                options.add(new SelectOption(userArea,userArea));
        }
        return options;
    }
    
    // PICKLIST SELEZIONE Anni per Trattative Chiuse
    public List<SelectOption> getElencoAnniTrCh() 
    {
        List<SelectOption> options = new List<SelectOption>();
        Date myDate = Date.Today();
        String sTodayYear = String.valueOf(myDate.year());
        String sTodayYear1 = String.valueOf(myDate.year() - 1);
        String sTodayYear2 = String.valueOf(myDate.year() - 2);
        options.add(new SelectOption('-','-')); 
        options.add(new SelectOption('2009','2009'));
        options.add(new SelectOption('2010','2010'));
        options.add(new SelectOption('2011','2011'));
        options.add(new SelectOption(sTodayYear2,sTodayYear2));
        options.add(new SelectOption(sTodayYear1,sTodayYear1));
        options.add(new SelectOption(sTodayYear,sTodayYear)); 
        return options;
    }
    
    // Cerca Clienti da spostare: impossibile spostare clienti in stato NON ATTIVO o in VARIAZIONE WEA
    public PageReference find() {
        isNotCliActive = false;
        String stato;
        clientiTrovati = null;
        firstClientiTrovati = new List<Account>();
        customClientiTrovati = new List <CustomAccount>();
        try {
            if(String.isNotBlank(ragSociale) || String.isNotBlank(macrocategoria) ||
                String.isNotBlank(city) || String.isNotBlank(prov) || String.isNotBlank(CAP)) { //BICSWT-334 aggiunto CAP
               // Roberto 18/06/2018
               //queryCli = 'Select Z_IDCliente__c, Name, Id, Z_Macrocategoria__c, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, RecordTypeId, Z_Stato_Cliente__c From Account Where ';
               //queryCli += 'Z_Region__c = '+'\''+selectedRegion.subString(1)+'\'';
               queryCli = 'Select Z_IDCliente__c, Name, Id, Z_Macrocat__c, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, RecordTypeId, Z_Stato_Cliente__c From Account Where ';
               queryCli += 'Z_MacroArea__c = '+'\''+selectedRegion +'\'';
               
                
               // Se Parto dalla REGION devo considerare solo i clienti assegnati all'RM corrispondente
               if(pageRegion_FTC == '/apex/cambioParcoRegionFTC')
                   queryCli += ' and OwnerId = '+'\''+userRM.Id+'\'';

               // Se Parto da un FTC verso la REGION devo considerare solo i suoi clienti
               if(pageFTC_Region == '/apex/cambioParcoFTCRegion') {
                
                   // Ricavo l'FTC titolare selezionato
                   String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
                   userFTC = userIdByFtcCode.get(ftcCodeOrig);
                   system.debug('§§§userFTC: '+userFTC);
                   queryCli += ' and OwnerId = '+'\''+userFTC.Id+'\'';
               }

               // Se Parto da un FTC verso un altro FTC devo considerare solo i suoi clienti
               if(pageFTC_FTC == '/apex/cambioParcoFTCFTC') {
                
                    // Verifico che Titolare e Destinatario siano diversi
                    if(selectedFTC == selectedFTCDest) {
                        m = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con quello Titolare dei clienti!';
                        isRagSoc = true;
                        return null;
                    }
                                    
                    // Ricavo l'FTC titolare selezionato
                    String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();  
                    String ftcCodeDest = selectedFTCDest.substring(0,selectedFTCDest.indexOf('-',0)).trim();     
                    userFTC = userIdByFtcCode.get(ftcCodeOrig);                      
                    queryCli += ' and OwnerId = '+'\''+userFTC.Id+'\'';
               }
                                            
               // Query per escludere i record selezionati e spostati
               //if(SetId != null) {
               if(!SetId.IsEmpty()) {   
                   queryCli += ' and Id NOT IN :SetId ';
               }
               // Roberto 18/06/2018
               //if(macrocategoria!=null && macrocategoria!='') queryCli += ' and Z_Macrocategoria__c like \''+'%'+macrocategoria+'%'+'\'';
               if(String.isNotBlank(macrocategoria) && macrocategoria != '-1') queryCli += ' and Z_Macrocat__c = \''+macrocategoria+'\'';
               if(String.isNotBlank(city)) queryCli += ' and Z_BillingCity_Norm__c like \''+'%'+Normalization.BasicNormalize(city)+'%'+'\'';
               if(String.isNotBlank(prov)) queryCli += ' and BillingState like \''+'%'+prov+'%'+'\'';
                if(String.isNotBlank(CAP)) queryCli += ' and BillingPostalCode like \''+'%'+CAP+'%'+'\'';
               
               if(ragSociale!=null && ragSociale!='') {
                   if(ragSociale.length() < 3) {
                       m = 'Occorre inserire almeno 3 caratteri nella Ragione sociale!';
                       isRagSoc = true;
                       clientiTrovati = null;
                       return null;
                   } else {
                       queryCli += ' and Z_Name_Norm__c like \''+'%'+Normalization.BasicNormalize(ragSociale)+'%'+'\'';
                       isRagSoc = false;
                       if(accFilter == 'Tutto') {
                           queryCli += ' Order By Name';
                       } else {                    
                           String f = accFilter + '%';
                           queryCli += ' and Name like \''+ f + '\' Order By Name';
                       }

                       clientiTrovati = database.query(queryCli);
                       system.debug('BOBH2O - SetId: '+SetId+' - queryCli: '+queryCli+' - clientiTrovati: '+clientiTrovati);
                    
                       if(clientiTrovati.size() > 2900) {
                           m = 'ATTENZIONE: Occorre aggiungere altri filtri di ricerca perché vengono estratti troppi clienti!';
                           isRagSoc = true;
                           clientiTrovati = null;
                           return null;
                       }                       
                   }
               } else {
                   isRagSoc = false;
                   if(accFilter == 'Tutto') {
                       queryCli += ' Order By Name';
                   } else {                    
                       String f = accFilter + '%';
                       queryCli += ' and Name like \''+ f + '\' Order By Name';
                   }
                   clientiTrovati = database.query(queryCli);
                   system.debug('BOBH2O - SetId: '+SetId+' - queryCli: '+queryCli+' - clientiTrovati: '+clientiTrovati);
                   if(clientiTrovati.size() > 2900) {
                       m = 'ATTENZIONE: Occorre aggiungere altri filtri di ricerca perché vengono estratti troppi clienti!';
                       isRagSoc = true;
                       clientiTrovati = null;
                       return null;
                   }                   
               }            

               if(clientiTrovati.isEmpty()) {
                   m = 'Nessun cliente trovato';
                   isRagSoc = true;
               } else {
                   isRagSoc = false;
                   isFindCli = true;
               }
               
               for(Account acc: clientiTrovati) {
                   if(acc.Z_Stato_Cliente__c == Cost.cliNonAttivo) {
                       stato = 'NON ATTIVO';
                   } else {
                       if(acc.RecordTypeId == Cost.RECORD_TYPE_WEA) {
                           stato = 'VARIAZIONE WEA';
                       } else {
                           stato = 'ATTIVO';
                       }
                   }                      
                   customClientiTrovati.add(new CustomAccount(false,acc,stato));
               }
                   
               // Ricavo i primi 5 clienti trovati
               if(customClientiTrovati.isEmpty()) {
                    accSize = 0;
               } else {
                    accSize = customClientiTrovati.size();
               }
               if(prevNextAcc == '')    
                   for(integer i=0; (i<accSize && i<=tableSize); i++)                      
                       firstClientiTrovati.add(clientiTrovati.get(i));
               else                
                   if(prevNextAcc=='prev') // Se premo "Pagina precedente"
                   {
                       if(currPositionAcc >= tablesize) 
                           for (integer i=(currPositionAcc-tableSize); (i<accSize && i<currPositionAcc); i++) {                    
                               firstClientiTrovati.add(clientiTrovati.get(i));
                           }
                           currPositionAcc = currPositionAcc - tablesize;
                           prevNextAcc = null;
                   } else                
                       if(prevNextAcc=='next') // Se premo "Pagina successiva"             
                       {
                           for (integer i=(currPositionAcc+tableSize); (i<accSize && i<currPositionAcc+ 2* tableSize); i++)                      
                           firstClientiTrovati.add(clientiTrovati.get(i));
  
                           currPositionAcc += tablesize;                    
                           prevNextAcc = null;
                       } else                
                           { 
                               for (integer i=currPositionAcc; (i<accSize && i<(currPositionAcc+tableSize)); i++)                      
                               firstClientiTrovati.add(clientiTrovati.get(i));
                       }
                       showPrevAcc = (currPositionAcc>= tableSize? true : false);            
                       showNextAcc = (currPositionAcc<(accSize-tableSize)? true : false);

               customClientiTrovati.clear();
               for(Account acc: firstClientiTrovati) {                    
                   if(acc.Z_Stato_Cliente__c == Cost.cliNonAttivo) {
                       stato = 'NON ATTIVO';
                   } else {
                       if(acc.RecordTypeId == Cost.RECORD_TYPE_WEA) {
                           stato = 'VARIAZIONE WEA';
                       } else {
                           stato = 'ATTIVO';
                       }
                   }
                   customClientiTrovati.add(new CustomAccount(false,acc,stato));
               }
                                                           
               showPrevAcc = (currPositionAcc>= tableSize? true : false);                
               showNextAcc = (currPositionAcc<(accSize-tableSize)? true : false); 
               isSelectedFtc = true; 
               if(!user_role.startsWith(Cost.RUOLO_FTC)) {
                   if(!user_role.startsWith(Cost.RUOLO_COO)) {  
                      isChangeFtc = true;
                   }
               }                  
            } else {
                m = 'Occorre inserire almeno un valore di ricerca!'; 
                isRagSoc = true;               
                clientiTrovati = null;
                isChangeFtc = false;
            }
        } catch(Exception e) {             
            return SystemMessage.controllerError('Errore in find'+' - accSize: '+accSize+' - tableSize: '+tableSize, e);        
        }
        return null;
    }

    // Cerca Opportunità 'aperte' da riassegnare
    public PageReference findTratt() {
        isNotCliActive = false;
        customTrattativeTrovate = new List <CustomTrattative>();
        
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;                
                               
        try {
            queryTratt = 'Select Name, Id, OwnerId, Z_IDtrattativa__c, Codice_Opportunita__c, StageName, Account.Name, Account.BillingCity, Z_Tipo_Negoziazione__c, Z_Tipo_MDN__c, Z_Val_Year_Dal__c, Z_Valido_dal__c From Opportunity Where ';
            queryTratt += 'Stagename IN ('+'\'Preventivazione'+'\','+'\'Negoziazione'+'\','+'\'Qualifica'+'\') and ';
            queryTratt += 'OwnerId = '+'\''+IDftcDim+'\' Order By Account.Name, Name';
            trattativeTrovate = database.query(queryTratt);

            if(trattativeTrovate.isEmpty()) {                   
                m = 'Nessuna opportunità esistente per l\'FTC Dimissionario selezionato.';
                isTrattDim = true;               
            } else {                   
                isTrattDim = false;                               
            }
            for(Opportunity opp : trattativeTrovate) {
                customTrattativeTrovate.add(new CustomTrattative(false,false,opp));
            }
        } catch(Exception e) {             
            return SystemMessage.controllerError('Errore in findTratt', e);        
        }
        return null;    
    }

    // Cerca Trattative aperte da riassegnare
    public PageReference findNewTrattative() {
        isNotCliActive = false;
        customNewTrattativeTrovate = new List <CustomNewTrattative>();

        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;

        System.debug('annoDal ' + annoDal + ' annoAl ' + annoAl);
        if(annoDal!='-' && annoAl!='-' &&  integer.valueOf(annoDal) > integer.valueOf(annoAl)) {
            m = 'L\'Anno Al non può essere antecedente l\'Anno Dal!';
            isTrattChDim = true;
            return null;
        }

        try {
            String queryTratt = 'Select Name, Id, Fase__c, OwnerId, Descrizione__c, Tipo_Trattativa__c, Modalita_Recupero__c, Cliente__r.Name, Cliente__r.BillingCity, Periodo_Dal__c, Periodo_Al__c From Trattativa__c Where ';
            queryTratt += 'Fase__c IN ('+'\'03'+'\','+'\'02'+'\','+'\'05'+'\','+'\'04'+'\') and Trattativa_Chiusa__c = false and ';
            String anniSel = '';
            if(annoDal!='-' && annoAl=='-'){
                anniSel = annoDal;
                queryTratt+= 'CALENDAR_YEAR(Periodo_Dal__c) IN ('+anniSel+') and ';
            } else if(annoAl!='-' && annoDal=='-'){
                anniSel = annoAl;
                queryTratt+= 'CALENDAR_YEAR(Periodo_Al__c) IN ('+anniSel+') and ';
            } else if(annoDal!='-' && annoAl!='-'){
                anniSel = '';
                Integer count = 0;
                do {
                    anniSel += string.valueOf(integer.valueOf(annoAl) - count)+',';
                    count++;
                } while (integer.valueOf(annoAl) - count >= integer.valueOf(annoDal));
                anniSel = String.isNotBlank(anniSel)?anniSel.removeEnd(','):annisel;
                queryTratt+= 'CALENDAR_YEAR(Periodo_Dal__c) IN ('+anniSel+') and CALENDAR_YEAR(Periodo_Al__c) IN ('+anniSel+') and ';
            }

            queryTratt += 'OwnerId = '+'\''+IDftcDim+'\' Order By Cliente__r.Name, Name';

            System.debug('queryTratt IDftcDim ' + IDftcDim);
            System.debug('queryTratt ' + queryTratt);
            List <Trattativa__c> trattativeTrovate = database.query(queryTratt);

            if(trattativeTrovate.isEmpty()) {
                m = 'Nessuna trattativa esistente per l\'FTC Dimissionario selezionato.';
                isTrattDim = true;
                return null;
            } else {
                if(trattativeTrovate.size()>1000){
                    m = 'Restringere il filtro ricerca per l\'FTC Dimissionario selezionato.';
                    isTrattDim = true;
                    return null;
                } else {
                    isTrattDim = false;
                }

            }
            for(Trattativa__c trat : trattativeTrovate) {
                customNewTrattativeTrovate.add(new CustomNewTrattative(false,false,trat, fasePicklist,tipoPicklist,modalitaPicklist));
            }
        } catch(Exception e) {
            return SystemMessage.controllerError('Errore in findNewTrattative', e);
        }
        return null;
    }

    public void getFaseList(){
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Fase__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        fasePicklist = new Map<String,String>();
        for( Schema.PicklistEntry v : values) {
            fasePicklist.put(v.getValue(),v.getLabel());
        }
    }
    public void getTipoList(){
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Tipo_Trattativa__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        tipoPicklist = new Map<String,String>();
        for( Schema.PicklistEntry v : values) {
            tipoPicklist.put(v.getValue(),v.getLabel());
        }
    }
    public void getModalitaList(){
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Modalita_Recupero__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        modalitaPicklist = new Map<String,String>();
        for( Schema.PicklistEntry v : values) {
            modalitaPicklist.put(v.getValue(),v.getLabel());
        }
    }

    // Cerca Trattative 'chiuse'
    public PageReference findNewTrattCh() {
        isTrattChDim = false;
        isNotCliActive = false;
        customNewTrattativeTrovate = new List <CustomNewTrattative>();

        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;

        // Verifico l'intervallo anni selezionato
        if(annoDal=='-') {
            m = 'Occorre selezionare l\'Anno Dal!';
            isTrattChDim = true;
            return null;
        }
        if(annoAl=='-') {
            m = 'Occorre selezionare l\'Anno Al!';
            isTrattChDim = true;
            return null;
        }
        if(integer.valueOf(annoDal) > integer.valueOf(annoAl)) {
            m = 'L\'Anno Al non può essere antecedente l\'Anno Dal!';
            isTrattChDim = true;
            return null;
        }
        String anniSel = '';
        Integer count = 0;
        do {
            anniSel += string.valueOf(integer.valueOf(annoAl) - count)+',';
            count++;
        } while (integer.valueOf(annoAl) - count >= integer.valueOf(annoDal));
        anniSel = String.isNotBlank(anniSel)?anniSel.removeEnd(','):annisel;
        try {
            String queryTratt = 'Select Name, Id, Fase__c, OwnerId, Descrizione__c, Tipo_Trattativa__c, Modalita_Recupero__c, Cliente__r.Name,Cliente__r.Z_Name_Norm__c, Cliente__r.BillingCity, Periodo_Dal__c, Periodo_Al__c From Trattativa__c Where ';
            // queryTratt += 'Fase__c IN ('+'\'07'+'\') and Trattativa_Chiusa__c = true and ';
            queryTratt += 'Fase__c IN ('+'\'07'+'\','+'\'05'+'\') and Trattativa_Chiusa__c = true and ';
            queryTratt += '((CALENDAR_YEAR(Periodo_Dal__c) IN ('+anniSel+') AND CALENDAR_YEAR(Periodo_Al__c) IN ('+anniSel+')) OR (Periodo_Dal__c >= '+annoDal+'-01-01 AND Periodo_Al__c <= '+annoAl+'-12-31)) and ';
            queryTratt += 'OwnerId = '+'\''+IDftcDim+'\' Order By Cliente__r.Name, Name';

            system.debug('queryTratt ' + queryTratt);
            trattativeNewToSave = database.query(queryTratt);

            if(trattativeNewToSave.isEmpty()) {
                m = 'Nessuna trattativa chiusa esistente per l\'FTC Dimissionario selezionato.';
                isTrattChDim = true;
                return null;
            } else {
                if(trattativeNewToSave.size()>1000){
                    m = 'Restringere il filtro ricerca per l\'FTC Dimissionario selezionato.';
                    isTrattChDim = true;
                    return null;
                } else {
                    isTrattChDim = false;

                    // Applico il filtro sul cliente se presente
                    if (cliTrattCh != null && cliTrattCh != '') {
                        String accNorm = Normalization.BasicNormalize(cliTrattCh);
                        List<Trattativa__c> trattTrovateXCli = new List<Trattativa__c>();
                        for (Trattativa__c trat : trattativeNewToSave) {
                            if (trat.Cliente__r.Z_Name_Norm__c.contains(accNorm)) {
                                trattTrovateXCli.add(trat);
                            }
                        }
                        if (!trattTrovateXCli.isEmpty()) {
                            trattativeNewToSave = trattTrovateXCli;
                        } else
                                trattativeNewToSave = null;
                    }
                }
            }


            for(Trattativa__c trat : trattativeNewToSave) {
                if(trat.Periodo_Dal__c != trat.Periodo_Al__c || String.valueOf(trat.Periodo_Dal__c.year()) != String.valueOf(trat.Periodo_Al__c.year())) {
                    customNewTrattativeTrovate.add(new CustomNewTrattative(false,true,trat, fasePicklist, tipoPicklist,modalitaPicklist));
                } else
                        customNewTrattativeTrovate.add(new CustomNewTrattative(false,false,trat, fasePicklist, tipoPicklist,modalitaPicklist));
            }


        } catch(Exception e) {
            return SystemMessage.controllerError('Errore in findTrattCh', e);
        }
        return null;
    }
    
    // Cerca Opportunità 'chiuse'
    public PageReference findTrattCh() {
        isTrattChDim = false;
        isNotCliActive = false;
        customTrattativeTrovate = new List <CustomTrattative>();
        
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;         
        
        // Verifico l'intervallo anni selezionato
        if(annoDal=='-') {
             m = 'Occorre selezionare l\'Anno Dal!';                   
             isTrattChDim = true;
             return null;
        }
        if(annoAl=='-') {
             m = 'Occorre selezionare l\'Anno Al!';                   
             isTrattChDim = true;
             return null;
        }
        if(integer.valueOf(annoDal) > integer.valueOf(annoAl)) {
            m = 'L\'Anno Al non può essere antecedente l\'Anno Dal!';                   
            isTrattChDim = true;
            return null;
        }
        String anniSel = '\'';
        Integer count = 0;
        do {
            anniSel += string.valueOf(integer.valueOf(annoAl) - count)+'\',\'';
            count++;
        } while (integer.valueOf(annoAl) - count >= integer.valueOf(annoDal));  
        anniSel = anniSel.substring(0,(anniSel.length() - 2));                     
        try {
            system.debug('°°°°IDftcDim: '+IDftcDim);
            system.debug('tratchiusa 1 °°°°IDftc: '+IDftc);
            queryTratt = 'Select Name, Id, Codice_Opportunita__c, StageName, OwnerId, Z_IDtrattativa__c, Account.Name, Account.Z_Name_Norm__c, Account.BillingCity, Z_Tipo_Negoziazione__c, Z_Tipo_MDN__c, Z_Val_Year_Dal__c, Z_Val_Year_Al__c, Z_Valido_dal__c, Z_Val_al__c From Opportunity Where ';
            queryTratt += 'Stagename IN ('+'\'Chiusa'+'\','+'\'Revocata'+'\') and ';
            queryTratt += '((Z_Val_Year_Dal__c IN ('+anniSel+') AND Z_Val_Year_Al__c IN ('+anniSel+')) OR (Z_Valido_dal__c >= '+annoDal+'-01-01 AND Z_Val_al__c <= '+annoAl+'-12-31)) and ';
            queryTratt += 'OwnerId = '+'\''+IDftcDim+'\' Order By Account.Name, Name';            

            trattativeTrovate = database.query(queryTratt);

            if(trattativeTrovate.isEmpty()) {                   
                m = 'Nessuna trattativa chiusa esistente per l\'FTC Dimissionario selezionato.';
                isTrattChDim = true;
            } else {                  
                isTrattChDim = false; 
                
                // Applico il filtro sul cliente se presente
                if(cliTrattCh!=null && cliTrattCh!='') {
                    String accNorm = Normalization.BasicNormalize(cliTrattCh);
                    List<Opportunity> trattTrovateXCli = new List<Opportunity>();
                    for(Opportunity opp : trattativeTrovate) {
                        if(opp.Account.Z_Name_Norm__c.contains(accNorm)) {
                            trattTrovateXCli.add(opp);
                        }
                    }
                    if(!trattTrovateXCli.isEmpty()) {
                        trattativeTrovate = trattTrovateXCli;
                    } else 
                        trattativeTrovate = new List<Opportunity>();
                } 
                
                // Filtro le Trattative Chiuse trovate in cui esiste già l'ftc destinatario nel Team Vendite
                List<OpportunityTeamMember> teamMemberExist = new List<OpportunityTeamMember>();
                teamMemberExist = [SELECT Id, OpportunityId FROM OpportunityTeamMember 
                                   WHERE UserId = :IDftc AND OpportunityId IN :trattativeTrovate]; 
                if(!teamMemberExist.isEmpty()) {
                    Boolean find = false;
                    List<Opportunity> trattTrovateXTM = new List<Opportunity>();
                    for(Opportunity opp : trattativeTrovate) {
                        find = false;
                        for(OpportunityTeamMember oppTm : teamMemberExist) {
                            if(opp.Id == oppTm.OpportunityId) {
                                find = true;
                            }
                        }
                        if(!find) {
                            trattTrovateXTM.add(opp);
                        }
                    }
                    if(!trattTrovateXTM.isEmpty()) {
                        trattativeTrovate = trattTrovateXTM;
                    } else 
                        trattativeTrovate = new List<Opportunity>();
                }
            }
            
            for(Opportunity opp : trattativeTrovate) { 
                if(opp.Z_Val_Year_Dal__c != opp.Z_Val_Year_Al__c || String.valueOf(opp.Z_Valido_dal__c.year()) != String.valueOf(opp.Z_Val_al__c.year())) {
                    customTrattativeTrovate.add(new CustomTrattative(false,true,opp));
                } else
                    customTrattativeTrovate.add(new CustomTrattative(false,false,opp));
            }
        } catch(Exception e) {             
            return SystemMessage.controllerError('Errore in findTrattCh', e);        
        }
        return null;    
    }    
    
    // Cerca i Progetti da riassegnare
    public PageReference findPrg() {
        isNotCliActive = false;
        customProgettiTrovati = new List <CustomProgetti>();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;       
        try {
            queryPrg = 'Select Z_ID_Opportunit__c, Z_Tipo_di_Opportunita__c, Z_ID_Cliente__c, Z_Account__r.Name, Z_Account__r.BillingState, Z_Account__r.BillingCity, Z_Account__c, OwnerId, Name, Id, Z_Stato_dell_Opportunit__c, Z_citta__c, Z_Provincia__c, Z_Nazione__c ';
            queryPrg += 'From Z_Progetto__c Where Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
            queryPrg += 'OwnerId = '+'\''+IDftcDim+'\' Order By Z_Account__r.Name, Name';            
            progettiTrovati = database.query(queryPrg);
            
            if(progettiTrovati.isEmpty()) {                   
                m = 'Nessun lavoro esistente per l\'FTC Dimissionario selezionato.';                   
                isPrgDim = true;               
            } else {                   
                isPrgDim = false;                               
            }
            for(Z_Progetto__c prg : progettiTrovati) {
                customProgettiTrovati.add(new CustomProgetti(false,prg));
            }
        } catch(Exception e) {             
            return SystemMessage.controllerError('Errore in findPrg', e);        
        }
        return null;    
    }   

    // Cerca i Clienti Coinvolti
    public PageReference findClCoinv() {
        isNotCliActive = false;
        customClCoinvTrovati = new List <CustomClientiCoinvolti>();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;
        String queryCC;
        try {
            queryCC = 'Select Z_Utente__c, Z_Titolare_Cliente__c, Z_Ruolo_Cliente__c, Z_Account__c, Z_Account__r.Name, Z_Progetto__c, Name, Id, Z_Progetto__r.Z_Stato_dell_Opportunit__c, Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c, Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c From Z_Clienti_Coinvolti__c ';
            queryCC += 'Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
            queryCC += '(Z_Utente__r.Id = '+'\''+IDftcDim+'\' or Z_Titolare_Cliente__c = '+'\''+IDftcDim+'\') and ';
            queryCC += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';
            clCoinvTrovati = database.query(queryCC);           
            if(clCoinvTrovati.isEmpty()) {                   
                m = 'Nessun cliente coinvolto esistente per l\'FTC Dimissionario selezionato.';                   
                isPrgDim = true;               
            } else {                   
                isPrgDim = false;                               
            }
            for(Z_Clienti_Coinvolti__c cc : clCoinvTrovati) {
                customClCoinvTrovati.add(new CustomClientiCoinvolti(false,cc));
            }
        } catch(Exception e) {             
            return SystemMessage.controllerError('Errore in findClCoinv', e);        
        }
        return null;
    }

    // Cerca i Team Azione
    public PageReference findTeamAz() {
        isNotCliActive = false;
        customTeamAzTrovati = new List <CustomTeamAzione>();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;
        String queryTa;
        try {            
            queryTa = 'Select Name , Id, Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Z_Progetto__r.Z_Stato_dell_Opportunit__c, Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c, Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c ';
            queryTa += 'From Z_Team_Azione__c Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
            queryTa += 'Z_Utente__r.Id = '+'\''+IDftcDim+'\' and ';
            queryTa += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';            
            teamAzTrovati = database.query(queryTa);           
            if(teamAzTrovati.isEmpty()) {                   
                m = 'Nessun team azione esistente per l\'FTC Dimissionario selezionato.';                   
                isPrgDim = true;               
            } else {                   
                isPrgDim = false;                               
            }
            for(Z_Team_Azione__c ta : teamAzTrovati) {
                customTeamAzTrovati.add(new CustomTeamAzione(false,ta));
            }
        } catch(Exception e) {             
            return SystemMessage.controllerError('Errore in findTeamAz', e);        
        }
        return null;        
    }
         
    // Carico i clienti selezionando la lettera iniziale    
    public PageReference SearchAcc() {
    
        isNotCliActive = false;

        // Ricarico i clienti in base alla lettera
        find();        
        return null;
    }
    
    // Seleziono tutti i clienti
    public PageReference seleziona() {
        isNotCliActive = false; 
        if(!firstClientiTrovati.isEmpty()) {
            for(Account acf: firstClientiTrovati)
                for(CustomAccount acc: customClientiTrovati)
                    if(acc.cliente == acf)
                        acc.sel = true;                     
        }
        return null;
    }

    // Deseleziono tutti i clienti
    public PageReference deseleziona() {
        isNotCliActive = false;
        if(!firstClientiTrovati.isEmpty()) {
            for(Account acf: firstClientiTrovati)
                for(CustomAccount acc: customClientiTrovati)
                    if(acc.cliente == acf)
                        acc.sel = false;                     
        }
        return null;
    }

    // Sposto i clienti selezionati nella tabella sottostante
    public PageReference sposta() {
        isNotCliActive = false;
        
        // Se un cliente non è nello stato ATTIVO oppure è in VARIAZIONE WEA non possiamo riassegnarlo
        for(CustomAccount acc: customClientiTrovati)
            if(acc.sel == true) {
                if(acc.stato != Cost.cliAttivo) {
                    msg = 'ATTENZIONE: deselezionare il cliente '+acc.cliente.Name+' perché non è possibile riassegnare un cliente Non Attivo oppure che si trova nello stato Variazione WEA!';
                    isNotCliActive = true;
                    return null;
                }
            }
        
        // Se l'utente è un FTC non può assegnare un cliente GG alla Region
        String uRName = 'FTC%';
        User u = [SELECT UserRoleId, Name, Id FROM User WHERE Id = :UserInfo.getUserId()];
        List<UserRole> uRList = [SELECT Name, Id FROM UserRole WHERE Id = :u.UserRoleId AND Name LIKE :uRName];
        if(!uRList.IsEmpty()) {
            if(pageFTC_Region == '/apex/cambioParcoFTCRegion') {
                for(CustomAccount acc: customClientiTrovati) {
                    if(acc.sel == true) {
                        // Roberto 18/06/2018
                        //if(acc.cliente.Z_Macrocategoria__c == Cost.MACROCAT_GG) {
                        if(acc.cliente.Z_Macrocat__c == Cost.MACROCAT_GG) {
                            msg = 'ATTENZIONE: non siete abilitati a riassegnare il cliente '+acc.cliente.Name+' perché è un GG! Questa operazione può essere eseguita solo da un responsabile Gestione Parco.';
                            isNotCliActive = true;
                            return null;    
                        }
                    }   
                }
            }
        }
        
        // Non si possono salvare e quindi spostare più di 50 clienti alla volta per evitare il superamento del numero massimo delle query
        Integer numCliSpostati = customClientiSelezionati.size();
        Integer numCliDaSpostare = 0;
        for(CustomAccount acc: customClientiTrovati)
            if(acc.sel == true) {
                numCliDaSpostare++; 
            }
        if(numCliSpostati + numCliDaSpostare > 50) {
            if(numCliSpostati == 50) {
                msg = 'ATTENZIONE: avete raggiunto il numero massimo di 50 clienti salvabili per volta, non ne potete spostare altri!';
            } else {
                msg = 'ATTENZIONE: non è possibile salvare più di 50 clienti per volta, ne potete spostare ancora '+(50-numCliSpostati)+'.';
            }
            isNotCliActive = true;
            return null;    
        }
            
        for(CustomAccount acc: customClientiTrovati)
            if(acc.sel == true) {
                customClientiSelezionati.add(acc);
                SetId.add(acc.cliente.Id);
            }
        find();
        return null;
    }

    // Cambio titolarità REGION --> FTC
    public PageReference salvaDaRegionAFtc() {
        
        // Non faccio nulla se non ho spostato i clienti da aggiornare
        if(SetId.isEmpty()) {
            msg = 'ATTENZIONE: selezionare almeno un cliente per cui eseguire il cambio di titolarità!';
            isNotCliActive = true;
            return null;
        }

        // Verifico che nessuno abbia disattivato o messo in stato WEA uno dei clienti selezionati
        List<Account> accSelList = [SELECT Id, Name, Z_Stato_Cliente__c, RecordTypeId FROM Account WHERE Id IN :SetId AND
                                   ((Z_Stato_Cliente__c = :Cost.cliNonAttivo) OR (RecordTypeId = :Cost.RECORD_TYPE_WEA))];
        if(!accSelList.isEmpty()) {
            for(Account acc: accSelList) {
                msg = 'ATTENZIONE: non è possibile riassegnare il cliente '+acc.Name+' perché nel frattempo è stato disattivato o messo in approvazione WEA da un altro utente! SVUOTARE I CLIENTI SELEZIONATI e RIPETERE LA SELEZIONE.';
                isNotCliActive = true;
                return null;
            }
        }

        isNotCliActive = false;
        system.debug('ES§§§ selectedFTC: '+selectedFTC);
        String ftcCode = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCode).Id;        
        SavePoint sp = database.setSavePoint();        

        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();
        
        // Alzo il flag di aggiornamento Cli e Nom
        Z_GestioneParcoClienti_BATCH__c gpcBatch = new Z_GestioneParcoClienti_BATCH__c();
        List<Z_GestioneParcoClienti_BATCH__c> gpcBatchOldList = [SELECT Id, Z_userId__c, Z_flag_Aggiornam_Cli_Nom_ATTIVO__c
                                                                 FROM Z_GestioneParcoClienti_BATCH__c
                                                                 WHERE Z_userId__c = :UserInfo.getUserId()
                                                                 FOR UPDATE];
        
        if(!gpcBatchOldList.isEmpty()) {
            //gpcBatchOldList[0].Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = true; 
            //update gpcBatchOldList[0]; 
            SystemMessage.MessageError('ATTENZIONE: è ancora in corso il BATCH dell\'elaborazione precedente, attendete qualche istante prima di eseguire la nuova modifica.'); 
            return null;
        } else {
            try {
                gpcBatch.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = true;
                gpcBatch.Z_userId__c = UserInfo.getUserId();
                insert gpcBatch;    
            } catch(Exception e){
                SystemMessage.MessageError(SystemMessage.getWellFormedMessage(e));
            }   
        }
                            
        // Per i Clienti selezionati eseguo il cambio di proprietà
        for(CustomAccount acc: customClientiSelezionati) {
            
            if(acc.sel) {
            
                acc.cliente.OwnerId = IDftc;
                List<Contact> lNom = [SELECT AccountId, Id, Name, OwnerId, Z_IDCliente__c, Z_Nominativo_Principale__c
                                        FROM Contact WHERE AccountId = :acc.cliente.Id];
                try {               
                    // Aggiorno il CLIENTE
                    update acc.cliente;
                    
                    // Memorizzo i clienti che sto cancellando e li cancello dalla lista per la Query
                    customClientiCancellati.add(acc);
                    SetId.remove(acc.cliente.Id);
                    
                    // Aggiorno il titolare dei NOMINATIVI corrispondenti
                    for(Contact nom: lNom) {
                        nom.OwnerId = acc.cliente.OwnerId;
                        update nom; 
                    }

                } catch(Exception e) {
                
                    database.RollBack(sp);
                                    
                    // Reset del custom setting
                    try {
                        delete cGestioneParcoCli; 
                        delete gpcBatch;
                    } catch(Exception ex) {
                        database.RollBack(sp);
                        return SystemMessage.controllerError('ERRORE IN AGGIORNAMENTO TITOLARE da REGION a FTC del CLIENTE: '+acc.cliente.Name, e);                                   
                        return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione',ex);
                    }
                
                    // Ricarico i clienti selezionabili e aggiorno la lista di quelli ancora da aggiornare
                    SearchAcc();
                    customClientiSelezionatiBis = new List <CustomAccount>();
                    for(CustomAccount accToDel: customClientiSelezionati) {
                        for(CustomAccount accDel: customClientiCancellati) {
                            if(accToDel.cliente.Id != accDel.cliente.Id) 
                                customClientiSelezionatiBis.add(accToDel);
                        }
                    }
                    customClientiSelezionati.clear();
                    customClientiSelezionati = customClientiSelezionatiBis;      
                    return SystemMessage.controllerError('ERRORE IN AGGIORNAMENTO da REGION a ftc del TITOLARE DEL CLIENTE: '+acc.cliente.Name, e);        
                }
            
            }
        }

        // *** Lancio il BATCH per aggiornare i CLIENTI COINVOLTI dei Progetti ***
        // ATTENZIONE: nei CC aggiorno il Venditore Associato con il nuovo Titolare solo se non è stato specificato oppure
        // se è stato specificato e coincide con l'utente che sto sostituendo
        // ATTENZIONE: nel caso della gestione FTC --> REGION non aggiorno il Venditore con l'RM ma con il Titolare del cliente di riferimento
        accSel = new List<Account>();
        lAccName = new List<String>();
        accSelBatch = '';
        for(CustomAccount acc: customClientiSelezionati) {
            
            if(acc.Sel) {           
                accSel.add(acc.cliente);
                lAccName.add(acc.cliente.Name);
                if(accSelBatch != null)
                    accSelBatch += '['+acc.cliente.Name+' ('+acc.cliente.Z_IDCliente__c+')],';
                else
                    accSelBatch = '['+acc.cliente.Name+' ('+acc.cliente.Z_IDCliente__c+')],';                   
            }
            
        }
        accSelBatch.substring( accSelBatch.length() - 2 );        
        BatchGestioneParco_PRGCliCoinv aggCliCoinv = new BatchGestioneParco_PRGCliCoinv(); 
        aggCliCoinv.page = pageRegion_FTC;
        aggCliCoinv.accSel = accSel;
        aggCliCoinv.lAccName = lAccName;
        aggCliCoinv.IDftc = IDftc;
        aggCliCoinv.IDrm = userRM.Id;
        aggCliCoinv.email = [SELECT Id, Email, Alias FROM User u WHERE Id = :UserInfo.GetUserId()].Email;
        
        system.debug('ALB - Before BATCH: '+accSel);
        
        if(!accSel.isEmpty()) {

            system.debug('ALB - Start BATCH: '+aggCliCoinv);

            // Alzo il flag che identifica che l'esecuzione del BATCH è in atto
            Z_GestioneParcoClienti_BATCH__c gpc = new Z_GestioneParcoClienti_BATCH__c();
            List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [SELECT Id, Z_UserId__c , Z_flag_Batch_PRG_CC_ATTIVO__c
                                                                  FROM Z_GestioneParcoClienti_BATCH__c
                                                                  WHERE Z_UserId__c = :UserInfo.getUserId()];
            if(!gpcBatchList.isEmpty()) {
                gpcBatchList[0].Z_flag_Batch_PRG_CC_ATTIVO__c = true;
                update gpcBatchList[0]; 
            } else {       
                gpc.Z_flag_Batch_PRG_CC_ATTIVO__c = true; 
                gpc.Z_UserId__c = UserInfo.getUserId();
                insert gpc;
            }   
                
            ID batchprocessid = Database.executeBatch(aggCliCoinv,10);
            
            // Salvo il record delle modifiche eseguite dal BATCH
            Z_Gestione_Parco_Log__c gpLog = new Z_Gestione_Parco_Log__c();
            gpLog.Z_ID_Batch__c = batchprocessid;
            gpLog.Z_Titolare_New__c = IDftc;
            gpLog.Z_Titolare_Old__c = userRM.Id;
            gpLog.Z_Elenco_Clienti__c = accSelBatch;
            try {
                insert gpLog;
            } catch(Exception e) {
                database.RollBack(sp);
                                
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                    delete gpcBatch;
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: Operazione da REGION a FTC non eseguita. ERRORE in Inserimento Log Batch ClCoinv.', e);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);
                }
                return SystemMessage.controllerError('ATTENZIONE: Operazione da REGION a FTC non eseguita. ERRORE in Inserimento Log Batch ClCoinv.', e);
            }
        }

        isNotCliActive = false;
        
        // Abbasso il flag che identifica la fase di aggiornamento di Cli e Nom
        List<Z_GestioneParcoClienti_BATCH__c> gpcExist = [SELECT Id, Z_UserId__c , Z_flag_Aggiornam_Cli_Nom_ATTIVO__c
                                                        FROM Z_GestioneParcoClienti_BATCH__c
                                                        WHERE Z_UserId__c = :UserInfo.getUserId()];
        if(!gpcExist.isEmpty()) {
            for(Z_GestioneParcoClienti_BATCH__c gpcb : gpcExist) {
                gpcb.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = false;    
                update gpcb;
            }
        }
        
        svuota();
        return null;
    }

    // Cambio titolarità FTC --> REGION
    public PageReference salvaDaFtcARegion() {

        // Non faccio nulla se non ho spostato i clienti da aggiornare
        if(SetId.isEmpty()) {
            msg = 'ATTENZIONE: selezionare almeno un cliente per cui eseguire il cambio di titolarità!';
            isNotCliActive = true;
            return null;
        }

        // Verifico che nessuno abbia disattivato o messo in stato WEA uno dei clienti selezionati
        List<Account> accSelList = [SELECT Id, Name, Z_Stato_Cliente__c, RecordTypeId FROM Account WHERE Id IN :SetId AND
                                   ((Z_Stato_Cliente__c = :Cost.cliNonAttivo) OR (RecordTypeId = :Cost.RECORD_TYPE_WEA))];
        if(!accSelList.isEmpty()) {
            for(Account acc: accSelList) {
                msg = 'ATTENZIONE: non è possibile riassegnare il cliente '+acc.Name+' perché nel frattempo è stato disattivato o messo in approvazione WEA da un altro utente! SVUOTARE I CLIENTI SELEZIONATI e RIPETERE LA SELEZIONE.';
                isNotCliActive = true;
                return null;
            }
        }

        isNotCliActive = false;
        
        String ftcCode = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCode).Id;        
        SavePoint sp = database.setSavePoint();        

        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();

        // Alzo il flag di aggiornamento Cli e Nom
        Z_GestioneParcoClienti_BATCH__c gpcBatch = new Z_GestioneParcoClienti_BATCH__c();
        List<Z_GestioneParcoClienti_BATCH__c> gpcBatchOldList = [SELECT Id, Z_userId__c, Z_flag_Aggiornam_Cli_Nom_ATTIVO__c
                                                                 FROM Z_GestioneParcoClienti_BATCH__c
                                                                 WHERE Z_userId__c = :UserInfo.getUserId()
                                                                 FOR UPDATE];

        if(!gpcBatchOldList.isEmpty()) {
            //gpcBatchOldList[0].Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = true;
            //update gpcBatchOldList[0]; 
            SystemMessage.MessageError('ATTENZIONE: è ancora in corso il BATCH dell\'elaborazione precedente, attendete qualche istante prima di eseguire la nuova modifica.'); 
            return null;
        } else {
            try {
                gpcBatch.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = true;
                gpcBatch.Z_userId__c = UserInfo.getUserId();
                insert gpcBatch;    
            } catch(Exception e){
                SystemMessage.MessageError(SystemMessage.getWellFormedMessage(e));
            }   
        }

        // Per i Clienti selezionati eseguo il cambio di proprietà
        for(CustomAccount acc: customClientiSelezionati) {
            
            if(acc.Sel) {           
                acc.cliente.OwnerId = userRM.Id;
                List<Contact> lNom = [SELECT AccountId, Id, Name, OwnerId, Z_IDCliente__c, Z_Nominativo_Principale__c
                                        FROM Contact WHERE AccountId = :acc.cliente.Id];
                try {               
                    // Aggiorno il CLIENTE
                    update acc.cliente;
    
                    // Memorizzo i clienti che sto cancellando e li cancello dalla lista per la Query
                    customClientiCancellati.add(acc);
                    SetId.remove(acc.cliente.Id);
                    
                    // Aggiorno il titolare dei NOMINATIVI corrispondenti
                    for(Contact nom: lNom) {
                        nom.OwnerId = acc.cliente.OwnerId;
                        update nom; 
                    }
                    
                } catch(Exception e) {
                
                    database.RollBack(sp);
                                    
                    // Reset del custom setting
                    try {
                        delete cGestioneParcoCli; 
                        delete gpcBatch;
                    } catch(Exception ex) {
                        database.RollBack(sp);
                        return SystemMessage.controllerError('ERRORE IN AGGIORNAMENTO TITOLARE da FTC a REGION del CLIENTE: '+acc.cliente.Name, e);                 
                        return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO da FTC a REGION del TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);
                    }
               
                    // Ricarico i clienti selezionabili e aggiorno la lista di quelli ancora da aggiornare
                    SearchAcc();
                    customClientiSelezionatiBis = new List <CustomAccount>();
                    for(CustomAccount accToDel: customClientiSelezionati) {
                        for(CustomAccount accDel: customClientiCancellati) {
                            if(accToDel.cliente.Id != accDel.cliente.Id) 
                                customClientiSelezionatiBis.add(accToDel);
                        }
                    }
                    customClientiSelezionati.clear();
                    customClientiSelezionati = customClientiSelezionatiBis;      
                    return SystemMessage.controllerError('ERRORE IN AGGIORNAMENTO da FTC a REGION del TITOLARE DEL CLIENTE: '+acc.cliente.Name, e);        
                }               
            }           
        }
     
        // *** Lancio il BATCH per aggiornare i CLIENTI COINVOLTI dei Progetti ***
        // ATTENZIONE: nei CC aggiorno il Venditore Associato con il Titolare del Progetto corrispondente
        // ed il Titolare del CC con l'RM della Region
        accSel = new List<Account>();
        lAccName = new List<String>();
        accSelBatch = '';
        for(CustomAccount acc: customClientiSelezionati) {
            
            if(acc.Sel) {           
                accSel.add(acc.cliente);
                lAccName.add(acc.cliente.Name);
                if(accSelBatch != null)
                    accSelBatch += '['+acc.cliente.Name+' ('+acc.cliente.Z_IDCliente__c+')],';
                else
                    accSelBatch = '['+acc.cliente.Name+' ('+acc.cliente.Z_IDCliente__c+')],';       
            }           
        }
        accSelBatch.substring( accSelBatch.length() - 2 );        
        BatchGestioneParco_PRGCliCoinv aggCliCoinv = new BatchGestioneParco_PRGCliCoinv(); 
        aggCliCoinv.page = pageFTC_Region;
        aggCliCoinv.accSel = accSel;
        aggCliCoinv.lAccName = lAccName;
        aggCliCoinv.IDftc = IDftc;   
        aggCliCoinv.IDrm = userRM.Id;
        aggCliCoinv.email = [SELECT Id, Email, Alias FROM User u WHERE Id = :UserInfo.GetUserId()].Email;
        if(!accSel.isEmpty()) {
            
            // Alzo il flag che identifica che il BATCH è in esecuzione
            Z_GestioneParcoClienti_BATCH__c gpc = new Z_GestioneParcoClienti_BATCH__c();
            List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [SELECT Id, Z_UserId__c , Z_flag_Batch_PRG_CC_ATTIVO__c
                                                                  FROM Z_GestioneParcoClienti_BATCH__c
                                                                  WHERE Z_UserId__c = :UserInfo.getUserId()];
            if(!gpcBatchList.isEmpty()) {
                gpcBatchList[0].Z_flag_Batch_PRG_CC_ATTIVO__c = true;
                update gpcBatchList[0]; 
            } else {       
                gpc.Z_flag_Batch_PRG_CC_ATTIVO__c = true; 
                gpc.Z_UserId__c = UserInfo.getUserId();
                insert gpc;
            }   
            
            ID batchprocessid = Database.executeBatch(aggCliCoinv,10);
         
            // Salvo il record delle modifiche eseguite dal BATCH
            Z_Gestione_Parco_Log__c gpLog = new Z_Gestione_Parco_Log__c();
            gpLog.Z_ID_Batch__c = batchprocessid;
            gpLog.Z_Titolare_New__c = userRM.Id;
            gpLog.Z_Titolare_Old__c = IDftc;
            gpLog.Z_Elenco_Clienti__c = accSelBatch;
            try {
                insert gpLog;
            } catch(Exception e) {
                database.RollBack(sp);
                              
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                    delete gpcBatch;
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: Operazione da FTC a REGION non eseguita. ERRORE in Inserimento Log Batch ClCoinv.', e);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO da FTC a REGION del TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);
                }
                return SystemMessage.controllerError('ATTENZIONE: Operazione non eseguita. ERRORE in Inserimento Log Batch ClCoinv.', e);
            }
        }
     
        isNotCliActive = false;

        // Abbasso il flag che identifica la fase di aggiornamento di Cli e Nom
        List<Z_GestioneParcoClienti_BATCH__c> gpcExist = [SELECT Id, Z_UserId__c , Z_flag_Aggiornam_Cli_Nom_ATTIVO__c
                                                          FROM Z_GestioneParcoClienti_BATCH__c
                                                          WHERE Z_UserId__c = :UserInfo.getUserId()];
        if(!gpcExist.isEmpty()) {
            for(Z_GestioneParcoClienti_BATCH__c gpcb : gpcExist) {
                gpcb.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = false;    
                update gpcb;
            }
        } 

        svuota();
        return null;
    }

    // Cambio titolarità FTC --> FTC
    public PageReference salvaDaFtcAFtc() {

        // Non faccio nulla se non ho spostato i clienti da aggiornare
        if(SetId.isEmpty()) {
            msg = 'ATTENZIONE: selezionare almeno un cliente per cui eseguire il cambio di titolarità!';
            isNotCliActive = true;
            return null;
        }

        // Verifico che nessuno abbia disattivato o messo in stato WEA uno dei clienti selezionati
        List<Account> accSelList = [SELECT Id, Name, Z_Stato_Cliente__c, RecordTypeId FROM Account WHERE Id IN :SetId AND
                                   ((Z_Stato_Cliente__c = :Cost.cliNonAttivo) OR (RecordTypeId = :Cost.RECORD_TYPE_WEA))];
        if(!accSelList.isEmpty()) {
            for(Account acc: accSelList) {
                msg = 'ATTENZIONE: non è possibile riassegnare il cliente '+acc.Name+' perché nel frattempo è stato disattivato o messo in approvazione WEA da un altro utente! SVUOTARE I CLIENTI SELEZIONATI e RIPETERE LA SELEZIONE.';
                isNotCliActive = true;
                return null;
            }
        }

        isNotCliActive = false;        
        String ftcCode = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCode).Id;   
        String ftcCodeDest = selectedFTCDest.substring(0,selectedFTCDest.indexOf('-',0)).trim();
        String IDftcDest = userIdByFtcCode.get(ftcCodeDest).Id;                
        SavePoint sp = database.setSavePoint();
        
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();

        // Alzo il flag di aggiornamento Cli e Nom
        Z_GestioneParcoClienti_BATCH__c gpcBatch = new Z_GestioneParcoClienti_BATCH__c();
        List<Z_GestioneParcoClienti_BATCH__c> gpcBatchOldList = [SELECT Id, Z_userId__c, Z_flag_Aggiornam_Cli_Nom_ATTIVO__c
                                                                 FROM Z_GestioneParcoClienti_BATCH__c
                                                                 WHERE Z_userId__c = :UserInfo.getUserId()
                                                                 FOR UPDATE];
        
        if(!gpcBatchOldList.isEmpty()) {
            //gpcBatchOldList[0].Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = true;
            //update gpcBatchOldList[0]; 
            SystemMessage.MessageError('ATTENZIONE: è ancora in corso il BATCH dell\'elaborazione precedente, attendete qualche istante prima di eseguire la nuova modifica.'); 
            return null;
        } else {
            try {
                gpcBatch.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = true;
                gpcBatch.Z_userId__c = UserInfo.getUserId();
                insert gpcBatch;    
            } catch(Exception e){
                SystemMessage.MessageError(SystemMessage.getWellFormedMessage(e));
            }   
        }

        //10/12/2020:fpini: spostamento query su Contact fuori dal ciclo for per evitare errore 'Too many queries'
        List<Id> customClientiSelezionatiIds = new List<Id>();
        for (CustomAccount tempAccount : customClientiSelezionati) {
            if(tempAccount.sel) {
                customClientiSelezionatiIds.add(tempAccount.cliente.Id);
            }
        }
        List<Contact> customClientiSelezionatiContactList = [
                SELECT AccountId, Id, Name, OwnerId, Z_IDCliente__c, Z_Nominativo_Principale__c
                FROM Contact
                WHERE AccountId IN :customClientiSelezionatiIds
        ];

        //11/12/2020:fpini: spostamento DML update acc, lNom fuori dal ciclo for per evitare errore 'Too many queries'
        List<Account> accountsToUpdate = new List<Account>();
        List<Contact> contactsToUpdate = new List<Contact>();

        // Per i Clienti selezionati eseguo il cambio di proprietà
        for(CustomAccount acc: customClientiSelezionati) {
            
            if(acc.sel) {
                // Aggiorno il CLIENTE
                acc.cliente.OwnerId = IDftcDest;
                accountsToUpdate.add(acc.cliente);

                // Aggiorno il titolare dei NOMINATIVI corrispondenti
                for(Contact tempContact : customClientiSelezionatiContactList) {
                    if (tempContact.AccountId == acc.cliente.Id) {
                        tempContact.OwnerId = acc.cliente.OwnerId;
                        contactsToUpdate.add(tempContact);
                    }
                }

                //11/12/2020:fpini: spostamento DML update acc, lNom fuori dal ciclo for per evitare errore 'Too many queries'
/*                List<Contact> lNom = [Select AccountId, Id, Name, OwnerId, Z_IDCliente__c, Z_Nominativo_Principale__c
                                        from Contact where AccountId = :acc.cliente.Id];*/
                /*try {
                    // Aggiorno il CLIENTE

                    update acc.cliente;

                    // Memorizzo i clienti che sto cancellando e li cancello dalla lista per la Query
                    customClientiCancellati.add(acc);
                    SetId.remove(acc.cliente.Id);

                    // Aggiorno il titolare dei NOMINATIVI corrispondenti
                    for(Contact nom: lNom) {
                        nom.OwnerId = acc.cliente.OwnerId;
                        //update nom;
                    }

                } catch(Exception e) {
                
                    database.RollBack(sp);
                                    
                    // Reset del custom setting
                    try {
                        delete cGestioneParcoCli;
                        delete gpcBatch;

                    } catch(Exception ex) {
                        database.RollBack(sp);
                        return SystemMessage.controllerError('ERRORE IN AGGIORNAMENTO da FTC a FTC del TITOLARE del CLIENTE: '+acc.cliente.Name, e);
                        return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO da FTC a FTC del TITOLARE DEL CLIENTE. Rieseguire l\'operazione.',ex);
                    }

                    // Ricarico i clienti selezionabili e aggiorno la lista di quelli ancora da aggiornare
                    SearchAcc();
                    customClientiSelezionatiBis = New List <CustomAccount>();
                    for(CustomAccount accToDel: customClientiSelezionati) {
                        for(CustomAccount accDel: customClientiCancellati) {
                            if(accToDel.cliente.Id != accDel.cliente.Id) 
                                customClientiSelezionatiBis.add(accToDel);
                        }
                    }
                    customClientiSelezionati.clear();
                    customClientiSelezionati = customClientiSelezionatiBis;      
                    return SystemMessage.controllerError('ERRORE IN AGGIORNAMENTO da FTC a FTC del TITOLARE DEL CLIENTE: '+acc.cliente.Name, e);
                }           */
            }           
        }

        //11/12/2020:fpini: spostamento DML update acc, lNom fuori dal ciclo for per evitare errore 'Too many queries'
        String updateAccountContactErrors = '';

        Database.SaveResult[] listSRAccountsToUpdate = database.update(accountsToUpdate, false);
        Integer i = 0;
        for (Database.SaveResult sr : listSRAccountsToUpdate) {
            if (!sr.isSuccess()) {
                String msgError = sr.getErrors()[0].getMessage();
                updateAccountContactErrors += ('Errore aggiornamento Cliente: ' + accountsToUpdate[i].Z_IDCliente__c + ' ' + msgError + '<br/>');
            }
            i++;
        }

        Database.SaveResult[] listSRContactsToUpdate = database.update(contactsToUpdate, false);
        i = 0;
        for (Database.SaveResult sr : listSRContactsToUpdate) {
            if (!sr.isSuccess()) {
                String msgError = sr.getErrors()[0].getMessage();
                updateAccountContactErrors += ('Errore aggiornamento Contatto: ' + contactsToUpdate[i].Name +
                        '- (Id:' + contactsToUpdate[i].Id + ') ' + msgError + ' ');
            }
            i++;
        }

        if (String.isNotBlank(updateAccountContactErrors)) {

            // Reset del custom setting
            try {
                delete cGestioneParcoCli;
                delete gpcBatch;
            } catch(Exception ex) {
            }

            Database.rollback(sp);

            return SystemMessage.messageError(updateAccountContactErrors);
        }
        
        // *** Lancio il BATCH per aggiornare i CLIENTI COINVOLTI dei Progetti ***
        // ATTENZIONE: nei CC aggiorno il Venditore Associato con il nuovo Titolare solo se non è stato specificato oppure
        // se è stato specificato e coincide con l'utente che sto sostituendo
        accSel = new List<Account>();
        lAccName = new List<String>();
        accSelBatch = '';
        for(CustomAccount acc: customClientiSelezionati) {
            
            if(acc.sel) {           
                accSel.add(acc.cliente);
                lAccName.add(acc.cliente.Name);
                if(accSelBatch != null)
                    accSelBatch += '['+acc.cliente.Name+' ('+acc.cliente.Z_IDCliente__c+')],';
                else
                    accSelBatch = '['+acc.cliente.Name+' ('+acc.cliente.Z_IDCliente__c+')],';                   
            }
            
        }
        accSelBatch.substring( accSelBatch.length() - 2 );        
        BatchGestioneParco_PRGCliCoinv aggCliCoinv = new BatchGestioneParco_PRGCliCoinv(); 
        aggCliCoinv.page = pageFTC_FTC;
        aggCliCoinv.accSel = accSel;
        aggCliCoinv.lAccName = lAccName;
        aggCliCoinv.IDftc = IDftcDest;
        aggCliCoinv.IDrm = IDftc;
        aggCliCoinv.email = [SELECT Id, Email, Alias FROM User u WHERE Id = :UserInfo.GetUserId()].Email;
        if(!accSel.isEmpty()) {
            
            // Alzo il flag che identifica che il BATCH è in esecuzione
            Z_GestioneParcoClienti_BATCH__c gpc = new Z_GestioneParcoClienti_BATCH__c();
            List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [SELECT Id, Z_UserId__c , Z_flag_Batch_PRG_CC_ATTIVO__c
                                                                  FROM Z_GestioneParcoClienti_BATCH__c
                                                                  WHERE Z_UserId__c = :UserInfo.getUserId()];
            if(!gpcBatchList.isEmpty()) {
                gpcBatchList[0].Z_flag_Batch_PRG_CC_ATTIVO__c = true;
                update gpcBatchList[0]; 
            } else {       
                gpc.Z_flag_Batch_PRG_CC_ATTIVO__c = true; 
                gpc.Z_UserId__c = UserInfo.getUserId();
                insert gpc;
            }   
            
            ID batchprocessid = Database.executeBatch(aggCliCoinv,10);
           
            // Salvo il record delle modifiche eseguite dal BATCH
            Z_Gestione_Parco_Log__c gpLog = new Z_Gestione_Parco_Log__c();
            gpLog.Z_ID_Batch__c = batchprocessid;
            gpLog.Z_Titolare_New__c = IDftcDest;
            gpLog.Z_Titolare_Old__c = IDftc;
            gpLog.Z_Elenco_Clienti__c = accSelBatch;
            try {
                insert gpLog;
            } catch(Exception e) {
                database.RollBack(sp);
                                
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                    delete gpcBatch;
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: Operazione da FTC a FTC non eseguita. ERRORE in Inserimento Log Batch ClCoinv.', e);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO da FTC a FTC del TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);
                }
                return SystemMessage.controllerError('ATTENZIONE: Operazione non eseguita. ERRORE in Inserimento Log Batch ClCoinv.', e);
            }
        }
   
        isNotCliActive = false;

        // Abbasso il flag che identifica la fase di aggiornamento di Cli e Nom
        List<Z_GestioneParcoClienti_BATCH__c> gpcExist = [SELECT Id, Z_UserId__c , Z_flag_Aggiornam_Cli_Nom_ATTIVO__c
                                                          FROM Z_GestioneParcoClienti_BATCH__c
                                                          WHERE Z_UserId__c = :UserInfo.getUserId()];
        if(!gpcExist.isEmpty()) {
            for(Z_GestioneParcoClienti_BATCH__c gpcb : gpcExist) {
                gpcb.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c = false;    
                update gpcb;
            }
        }

        svuota();
        return null;
    }
    
    static GestioneParcoClienti__c getcGestioneParcoCliBase() {
        
        GestioneParcoClienti__c cGestioneParcoCli = new GestioneParcoClienti__c();
        List<GestioneParcoClienti__c> gpOldList = [
                SELECT  Id, setupOwnerId, flag_disattiva_trigger_e_reg_conv__c
                FROM    GestioneParcoClienti__c
                WHERE   setupOwnerId = :UserInfo.getUserId()
        ];
        
        if (!gpOldList.isEmpty()) {
            gpOldList[0].flag_disattiva_trigger_e_reg_conv__c = true;
            update gpOldList[0];
        } else {
            cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c = true;
            cGestioneParcoCli.setupOwnerId = UserInfo.getUserId();
            insert cGestioneParcoCli;
        }
        return cGestioneParcoCli;
    }
    
    // Apre Team Clienti
    public PageReference pageTeamClienti() {
        aggTeamCli = true;
        aggTeamVend = false;
        isNotCliActive = false;
        existTeamCli = false;
        
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Opportunità FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            aggTeamCli = false;
            return null;
        } 
        lTmemb = [SELECT UserId, AccountId, TeamMemberRole, Account.Z_IDCliente__c, Account.Name, Account.BillingState, Account.BillingCountry,
                    Account.BillingCity 
                  FROM AccountTeamMember WHERE UserId = :IDftcDim];
        if(lTmemb.isEmpty()) {
            msg = 'L\'FTC Dimissionario selezionato non appartiene a nessun Team Cliente';
            isNotCliActive = true;
            existTeamCli = false;
            return null;
        } else {
            existTeamCli = true;
        }
        return null;
    }

    // Apre Team Vendite
    public PageReference pageTeamVendite() {
        aggTeamVend = true;
        aggTeamCli = false;
        isNotCliActive = false;
        
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Opportunità FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            aggTeamVend = false;
            return null;
        }
        lOppTmemb = [SELECT UserId, TeamMemberRole, OpportunityId, Opportunity.Name, Opportunity.Z_IDtrattativa__c, Opportunity.Codice_Opportunita__c, Opportunity.StageName, User.Name
                     FROM OpportunityTeamMember
                     WHERE UserId = :IDftcDim
                     AND Opportunity.StageName IN ('Preventivazione','Negoziazione','Qualifica')
                     AND Opportunity.OwnerId != :IDftcDim
                     ORDER BY Opportunity.Name, User.Name ];
        if(lOppTmemb.isEmpty()) {
            msg = 'L\'FTC Dimissionario selezionato non appartiene a nessun Team Vendite Opportunità';
            isNotCliActive = true;
            existTeamVend = false;
            return null;
        } else {
            existTeamVend = true;
        }
        return null;
    }

    // Apre Clienti Coinvolti
    public PageReference pageCliCoinv() {
        isNotCliActive = false;
        
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Clienti Coinvolti FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msgType = 'error';
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }
        
        // Cerco il Dimissionario nei Clienti Coinvolti di Progetti NON CHIUSI di cui non è titolare
        // Roberto 07/04/2017 per dismissione campo Z_Refernte__c
        //lCliCoinv = [Select Z_Utente__c, Z_Titolare_Cliente__c, Z_Ruolo_Cliente__c, Z_Referente__c, Z_Progetto__c, Z_Account__c, Name, Id
        //             From Z_Clienti_Coinvolti__c 
        //             Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
        //             and (Z_Utente__c = :IDftcDim or Z_Titolare_Cliente__c = :IDftcDim)
        //             and Z_Progetto__r.OwnerId != :IDftcDim];   
                     
         lCliCoinv = [SELECT Z_Utente__c, Z_Titolare_Cliente__c, Z_Ruolo_Cliente__c, Z_Progetto__c, Z_Account__c, Name, Id
                     FROM Z_Clienti_Coinvolti__c
                     WHERE Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                     AND (Z_Utente__c = :IDftcDim OR Z_Titolare_Cliente__c = :IDftcDim)
                     AND Z_Progetto__r.OwnerId != :IDftcDim];
                     
                
        if(lCliCoinv.isEmpty()) {
            msg = 'L\'FTC Dimissionario selezionato non è presente nei Clienti Coinvolti';
            isNotCliActive = true;
            return null;
        } else {
            findClCoinv();
            pageAggCliCoinv = '/apex/cambioCliCoinvolti';
            return (new PageReference(pageAggCliCoinv));
        }
        return null;    
    }
    
    // Apre Team Azione
    public PageReference pageTAz() {
        isNotCliActive = false;
        
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Team Azione FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msgType = 'error';
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }
        
        // Cerco il Dimissionario nei Team Azione di Progetti NON CHIUSI di cui non è titolare
        lTaz = [SELECT Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, IsDeleted, Id FROM Z_Team_Azione__c
                WHERE Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                AND Z_Utente__c = :IDftcDim
                AND Z_Progetto__r.OwnerId != :IDftcDim];
        if(lTaz.isEmpty()) {
            msg = 'L\'FTC Dimissionario selezionato non è presente nei Team Azione';
            isNotCliActive = true;
            return null;
        } else {
            findTeamAz();
            pageAggTeamAz = '/apex/cambioTeamAzione';
            return (new PageReference(pageAggTeamAz));
        }
        return null;    
    }
        
    // Aggiorna Team Clienti FTC DIMISSIONARIO
    public PageReference aggiornaTeamCliDim() {

        isNotCliActive = false;
        
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Opportunità FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msgType = 'error';
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }
        
        // Aggiornamento
        SavePoint sp = database.setSavePoint();        
        List<AccountTeamMember> lTmembNew = new List<AccountTeamMember>();
        system.debug('ALB lTmemb agg:'+lTmemb);
        if(!lTmemb.isEmpty()) {
            
            // Riassegna
            if(riassegnaTeamCli) {
                
                for(AccountTeamMember accTmemb : lTmemb) {
                    AccountTeamMember accTmembNew = new AccountTeamMember();
                    accTmembNew.UserId = IDftc;
                    accTmembNew.AccountId = accTmemb.AccountId;
                    accTmembNew.TeamMemberRole = accTmemb.TeamMemberRole;
                    lTmembNew.add(accTmembNew);
                }               
                try {
                    insert lTmembNew; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO [1] TEAM MEMBER CLIENTI DELL\'FTC '+selectedFTCDim, ex);
                }
                try {
                    delete lTmemb;
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO [2] TEAM MEMBER CLIENTI DELL\'FTC '+selectedFTCDim, ex);
                }
            }
            
            // Elimina
            if(eliminaTeamCli) {
                try {
                    delete lTmemb; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM MEMBER CLIENTI DELL\'FTC '+selectedFTCDim, ex);
                }               
            }
        }

        // Reset nel caso di operazione correttamente eseguita
        msgType = 'info';
        msg = 'Aggiornamento correttamente eseguito.';
        isNotCliActive = true;
        aggTeamCli = false;
        aggTeamVend = false;
        existTeamCli = false;
        return null;
    }

    // Aggiorna Team Vendite Opportunità FTC DIMISSIONARIO
    public PageReference aggiornaTeamVendTrattDim() {

        isNotCliActive = false;
        
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Opportunità FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msgType = 'error';
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }

        // Aggiornamento
        SavePoint sp = database.setSavePoint();       
        List<OpportunityTeamMember> lOppTmembNew = new List<OpportunityTeamMember>();
        List<OpportunityTeamMember> lOppTmembNewUpsert = new List<OpportunityTeamMember>();
        if(!lOppTmemb.isEmpty()) {
        
            // RIASSEGNA
            if(riassegnaTeamVendite) {
                
                // Verifico che non ci siano clienti di cui l'Ftc Dimissionario sia titolare ed in quel caso blocco tutto
                List<Account> lAcc = [SELECT Z_IDCliente__c, Name, Id FROM Account
                                     //  Where Z_macroarea__c = :selectedRegion.subString(1)
                                      WHERE Z_macroarea__c = :selectedRegion
                                      AND Z_Stato_Cliente__c != :Cost.cliNonAttivo
                                      AND RecordTypeId != :Cost.RECORD_TYPE_WEA
                                      AND OwnerId = :IDftcDim];

                if(!lAcc.IsEmpty()) {
                    msg = 'ATTENZIONE: impossibile aggiornare il Team Vendite per l\'FTC '+selectedFTCDim+
                          ' perché esistono clienti di cui è ancora Titolare.'+
                          ' Occorre cambiare la titolarità di questi per poter proseguire.';
                    isNotCliActive = true;
                    existTeamVend = false;
                    return null;    
                } else {
                    existTeamVend = true;   
                }

                // Cancello l'Ftc Dimissionario da tutti i Team Vendite in cui è presente                                                            
                if(!lOppTmemb.isEmpty()) {
                    try {
                        delete lOppTmemb; 
                    } catch(Exception ex) {
                        database.RollBack(sp);
                        return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO/CANCELLAZIONE TEAM MEMBER OPPORTUNITA\' DELL\'FTC '+selectedFTCDim, ex);
                    }
                }
                     
                // In tutte le Trattative esistenti che rispettano le condizioni richieste e di cui l'Ftc Destinatario non è
                // titolare, verifico se lui è presente come titolare del cliente di riferimento o del GG punto vendita o della
                // sede invio MO o del Team Azione del progetto associato ed in questi casi lo aggiungo nel Team Vendite con 
                // il ruolo corrispondente 
                List<Opportunity> lOppDest = new List<Opportunity>();
                lOppDest = [SELECT Id, Name, OwnerId, Z_Sede_Invio_Materiale_Omaggio__c, Z_Sede_Invio_Materiale_Omaggio__r.OwnerId,
                                   Z_IdProg__c, Z_GGRiferimento__c, Z_GGRiferimento__r.OwnerId, Codice_Opportunita__c, StageName,
                                   AccountId, Account.OwnerId FROM Opportunity
                            WHERE Opportunity.StageName IN ('Preventivazione','Negoziazione','Qualifica')
                            AND Opportunity.OwnerId != :IDftc
                                ORDER BY Opportunity.Name];

                if(!lOppDest.IsEmpty()) {
                    
                    // Ricavo una mappa con i titolari delle trattative trovate
                    Map<Id,Id> mOppOwnerId = new Map<Id,Id>();
                    for(Opportunity opp : lOppDest) {
                        mOppOwnerId.put(opp.Id,opp.OwnerId);    
                    }
                    
                    // Creo la lista dei Team Member da aggiornare per ogni trattativa trovata
                    List<Z_Progetto__c> lPrgTAz = new List<Z_Progetto__c>();
                    Map<Id,Id> mOppPrg = new Map<Id,Id>();
                    for(Opportunity opp : lOppDest) {
                                    
                        // Verifico se Destinatario = Titolare del cliente di riferimento
                        if(opp.Account.OwnerId == IDftc) {
                            
                            //30/07/2018:ABorsani:aggiornata per
                            //          CRM-1086: consentire l'erogazione delle trattative vertical anche ai coordinatori di macroarea
                            lOppTmembNew.add(Util_OppTeamMember.createOTM(IDftc, opp.Id, Util_OppTeamMember.TITOLARE_CLIENTE, Util.Permission.READ.Name()));
                            //
                        }
                        
                        // Verifico se Destinatario = Titolare del GG punto vendita
                        if(opp.Z_GGRiferimento__r.OwnerId == IDftc) {
                            
                            //30/07/2018:ABorsani:aggiornata per
                            //          CRM-1086: consentire l'erogazione delle trattative vertical anche ai coordinatori di macroarea
                            lOppTmembNew.add(Util_OppTeamMember.createOTM(IDftc, opp.Id, Util_OppTeamMember.TITOLARE_GG_RIF, Util.Permission.READ.Name()));
                            // 
                        }
                        
                        // Verifico se Destinatario = Titolare della sede invio MO
                        if(opp.Z_Sede_Invio_Materiale_Omaggio__r.OwnerId == IDftc) {
                            
                            //30/07/2018:ABorsani:aggiornata per
                            //          CRM-1086: consentire l'erogazione delle trattative vertical anche ai coordinatori di macroarea
                            lOppTmembNew.add(Util_OppTeamMember.createOTM(IDftc, opp.Id, Util_OppTeamMember.TITOLARE_SEDE_MO, Util.Permission.READ.Name()));
                            //
                        }
                        
                        // Ricavo i progetti eventualmente associati alle trattative
                        if(opp.Z_IdProg__c != null) {
                            lPrgTAz.add(new Z_Progetto__c(Id = opp.Z_IdProg__c));   
                            mOppPrg.put(opp.Id,opp.Z_IdProg__c);
                        }
                    }
                    
                    // Per i progetti trovati verifico che i membri del TAz siano in
                    // Team Vendite della trattativa associata, per il Dimissionario
                    // lo sostituisco con il Destinatario
                    if(!mOppPrg.IsEmpty()) {
                        
                        Set <Id> oppSetId = mOppPrg.keySet();
                        
                        // Recupero i Team Azione di tutti i progetti associati
                        List<Z_Team_Azione__c> lTAz = [SELECT Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c
                                                       FROM Z_Team_Azione__c
                                                       WHERE Z_Progetto__c IN :lPrgTAz];
                        
                        Id usOTMId;
                        
                        // Scorro le trattative, recupero il progetto associato e gli utenti da inserire in Team Vendite dal suo Team Azione
                        for(id oppId : oppSetId) {
                            
                            Id idPrg = mOppPrg.get(oppId);
                            
                            for(Z_Team_Azione__c ta : lTAz) {
                                if(idPrg == ta.Z_Progetto__c) {
                                    
                                    // Sostituisco il Dimissionario con il Destinatario se è presente in TAz
                                    usOTMId = (ta.Z_Utente__c == IDftcDim)? IDftc : ta.Z_Utente__c;
                                    
                                    // Aggiungo l'utente solo se non coincide con il titolare della trattativa corrispondente
                                    if(usOTMId != mOppOwnerId.get(oppId))
                                        //30/07/2018:ABorsani:aggiornata per
                                        //          CRM-1086: consentire l'erogazione delle trattative vertical anche ai coordinatori di macroarea
                                        lOppTmembNew.add(Util_OppTeamMember.createOTM(usOTMId, oppId, Util_OppTeamMember.FTC_TEAM_AZIONE, Util.Permission.READ.Name()));
                                        //
                                }
                            }
                        }                       
                    }
                                        
                    // Scorro il Team Vendite dei Progetti e lo aggiungo al Team Vendite complessivo
                    // solo se in questo l'utente non è già presente e se non è il titolare della trattativa
                    if(!lOppTmembNewUpsert.IsEmpty()) {
                        for(OpportunityTeamMember tvPrg : lOppTmembNewUpsert) {
                            Boolean findUtente = false;
                            for(OpportunityTeamMember tv : lOppTmembNew) {
                                if(tvPrg.OpportunityId == tv.OpportunityId && tvPrg.UserId == tv.UserId) {
                                    findUtente = true;      
                                }
                                if(tvPrg.UserId == tv.UserId) {
                                    findUtente = true;  
                                }
                            }
                            if(!findUtente) {
                                OpportunityTeamMember tm = new OpportunityTeamMember();
                                tm.TeamMemberRole = tvPrg.TeamMemberRole;
                                tm.UserId = tvPrg.UserId;
                                tm.OpportunityId = tvPrg.OpportunityId; 
                                lOppTmembNew.add(tm);
                            }   
                        }
                    }
                    
                    // Aggiorno
                    if(!lOppTmembNew.IsEmpty()) {
                        try {
                            upsert lOppTmembNew;
                        } catch(Exception ex) {
                            database.RollBack(sp);
                            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM MEMBER OPPORTUNITA\' DELL\'FTC '+selectedFTCDim+
                                                                 ' con l\'FTC '+selectedFTC, ex);
                        }                       
                    }                                                                                 
                }
            }   
            
            // ELIMINA
            if(eliminaTeamVendite) {
                try {
                    delete lOppTmemb; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM MEMBER OPPORTUNITA\' DELL\'FTC '+selectedFTCDim, ex);
                }   
            }

        }

        // AGGIUNGI
        if(aggiungiTeamVendite) {
            system.debug('tratchiusa 2');
            // Recupero le Trattative CHIUSE di cui è titolare l'FTC Sorgente ed i corrispondenti TeamMember
            // con l'FTC Destinatario
            List<Opportunity> lOppSorg = new List<Opportunity>();
            lOppSorg = [SELECT Id, Name, OwnerId, Z_Sede_Invio_Materiale_Omaggio__c, Z_Sede_Invio_Materiale_Omaggio__r.OwnerId,
                                Z_IdProg__c, Z_GGRiferimento__c, Z_GGRiferimento__r.OwnerId,AccountId, Account.OwnerId,
                                (SELECT UserId, TeamMemberRole, OpportunityId FROM OpportunityTeamMembers WHERE UserId = :IDftc)
                        FROM Opportunity
                        WHERE Opportunity.StageName IN ('Chiusa','Revocata')
                            AND Opportunity.OwnerId = :IDftcDim
                        ORDER BY Opportunity.Name];
                                
            // Aggiungo l'FTC Destinatario al Team Vendite delle Trattative trovate con una causale diversa dalle altre
            // a meno che non sia già presente          
            if(!lOppSorg.IsEmpty()) {
                List<OpportunityTeamMember> ltm = new List<OpportunityTeamMember>();
                for(Opportunity opp : lOppSorg) {
                    if(opp.OpportunityTeamMembers.isEmpty()) {
                        ltm.add(new OpportunityTeamMember(OpportunityId=opp.Id,TeamMemberRole='Nuovo Titolare Cliente/GG/Sede Invio MO',UserId=IDftc)); 
                    }
                }
                if(!ltm.IsEmpty()) {
                    try {
                        insert ltm; 
                    } catch(Exception ex) {
                        database.RollBack(sp);
                        return SystemMessage.controllerError('ATTENZIONE: ERRORE IN INSERIMENTO TEAM MEMBER OPPORTUNITA\' DELL\'FTC '+selectedFTC, ex);
                    }
                }                           
            }

        }
        
        // Reset       
        msgType = 'info';
        msg = 'Aggiornamento correttamente eseguito.';
        isNotCliActive = true;
        aggTeamCli = false;
        aggTeamVend = false;
        existTeamVend = false;
        return null;
    }
    
    // Apre Aggiornamento Progetti Dimissionario
    public PageReference pageAggPrg() {
        aggTeamVend = false;
        aggTeamCli = false;
               
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Lavori FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }       
        findPrg();
        pageAggProgetti = '/apex/cambioTitolareProgettiDimissionario';
        return (new PageReference(pageAggProgetti));
    }



    // Apre Aggiornamento Trattative Dimissionario
    ////BICSWT-334 nuovo tab per ricerca trattative
    public PageReference pageAggNewTrattative() {
        exceptionMessage  ='';
        exceptionTitle = '';
        aggTeamVend = false;
        aggTeamCli = false;
        isNotCliActive = false;
        showFilterTr = false;

        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;
        title_dim = 'Trattativa FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }
        //findNewTrattative();
        selAnnoAl = getElencoAnniTrCh();
        selAnnoDal = getElencoAnniTrCh();
        pageAggTrattative = '/apex/cambioTitolareNewTrattativeDimissionario';
        return (new PageReference(pageAggTrattative));
    }




    // Apre Aggiornamento Opportunità Dimissionario
    public PageReference pageAggTrattative() {

        aggTeamVend = false;
        aggTeamCli = false;
        isNotCliActive = false;
        showFilterTr = false;
                
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Opportunità FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }
        findTratt();
        pageAggTrattative = '/apex/cambioTitolareTrattativeDimissionario';
        return (new PageReference(pageAggTrattative));
    }

    // Apre Aggiornamento Trattative Chiuse
    public PageReference pageAggNewTrattativeCh() {

        aggTeamVend = false;
        aggTeamCli = false;
        isNotCliActive = false;
        showFilterTr = false;
        customNewTrattativeTrovate = new List <CustomNewTrattative>();

        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;
        title_dim = 'Opportunità Chiuse FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }

        selAnnoAl = getElencoAnniTrCh();
        selAnnoDal = getElencoAnniTrCh();
        pageAggTrattative = '/apex/cambioTitNewTrattChiuseDimiss';
        return (new PageReference(pageAggTrattative));
    }


    // Apre Aggiornamento Opportunità Chiuse
    public PageReference pageAggTrattativeCh() {

        aggTeamVend = false;
        aggTeamCli = false;
        isNotCliActive = false;
        showFilterTr = false;
        customTrattativeTrovate = new List <CustomTrattative>();
                
        // Verifico che Dimissionario e Destinatario siano diversi
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        title_dim = 'Opportunità Chiuse FTC '+selectedFTCDim;
        if(IDftc == IDftcDim) {
            msg = 'ATTENZIONE: l\'FTC Destinatario non può coincidere con il Dimissionario!';
            isNotCliActive = true;
            return null;
        }
                                 
        selAnnoAl = getElencoAnniTrCh();
        selAnnoDal = getElencoAnniTrCh();
        pageAggTrattative = '/apex/cambioTitolareTrattChiuseDimissionario';
        return (new PageReference(pageAggTrattative));
    }

    public PageReference pageBackTratt() {
        pageBack = '/apex/cambioTitolaritaDimissionario';
        return (new PageReference(pageBack));
    }

    public PageReference pageBackPrg() {
        pageBack = '/apex/cambioTitolaritaDimissionario';
        return (new PageReference(pageBack));
    }
    
    public PageReference pageBackDim() {
        selectedFTCDim = '';
        selectedFTC = '';
        pageBack = '/apex/gestioneParcoUtenti';
        return (new PageReference(pageBack));
    }

    public PageReference pageBackRegFTC() {
        changeFtc();
        selectedFTC = '';
        isRagSoc = false;
        pageRegion_FTC = '';
        pageFTC_Region = '';
        pageFTC_FTC = '';
        setId.clear();
        currPositionAcc = 0;                        
        accFilter='Tutto';
        pageBack = '/apex/gestioneParcoUtenti';
        return (new PageReference(pageBack));
    }

    public PageReference pageBackFTCReg() {
        changeFtc();
        selectedFTC = '';
        isRagSoc = false;
        pageRegion_FTC = '';
        pageFTC_Region = '';
        pageFTC_FTC = '';
        setId.clear();
        currPositionAcc = 0;                        
        accFilter='Tutto';
        pageBack = '/apex/gestioneParcoUtenti';
        return (new PageReference(pageBack));
    }
    
    public PageReference pageBackFTCFTC() {
        changeFtc();
        selectedFTC = '';
        selectedFTCDest = '';
        isRagSoc = false;
        pageRegion_FTC = '';
        pageFTC_Region = '';
        pageFTC_FTC = '';
        setId.clear();
        currPositionAcc = 0;                        
        accFilter='Tutto';
        pageBack = '/apex/gestioneParcoUtenti';
        return (new PageReference(pageBack));
    }

    public PageReference pageBackVerifiche() {
        changeFtc();
        selectedFTC = '';
        selectedFTCDest = '';
        isRagSoc = false;
        pageRegion_FTC = '';
        pageFTC_Region = '';
        pageFTC_FTC = '';
        setId.clear();
        pageBack = '/apex/gestioneParcoUtenti';
        return (new PageReference(pageBack));
    }
                
    public PageReference pageBackAggTeamCli() {
        aggTeamCli = false;
        aggTeamVend = false;
        isNotCliActive = false;
        existTeamCli = false;
        existTeamVend = false;
        pageBack = '/apex/cambioTitolaritaDimissionario';
        return (new PageReference(pageBack));
    }
    
    public PageReference pageBackAggTeamVen() {
        aggTeamCli = false;
        aggTeamVend = false;
        isNotCliActive = false;
        existTeamCli = false;
        existTeamVend = false;
        pageBack = '/apex/cambioTitolaritaDimissionario';
        return (new PageReference(pageBack));
    }
        
    public void showFilterTratt() {
        showFilterTr = true;
    }



    // Salva titolarità Trattative
    public PageReference salvaNewTratt() {
        exceptionMessage  ='';
        exceptionTitle = '';
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliOwner();

        SavePoint sp = database.setSavePoint();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;

        trattativeNewToSave = new List <Trattativa__c>();
        customNewTrattativeNotToSave = new List <CustomNewTrattative>();

        for(CustomNewTrattative tr : customNewTrattativeTrovate) {
            if(tr.sel == true) {
                tr.trattativa.OwnerId = IDftc;
                trattativeNewToSave.add(tr.trattativa);
            } else {
                customNewTrattativeNotToSave.add(tr);
            }
        }

        // Salvataggio
        try {
            update trattativeNewToSave;
        } catch(Exception e) {
            exceptionTitle = 'ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE TRATTATIVA';
            exceptionMessage  = e.getMessage();
            String errorMessage = e.getMessage();
            if (exceptionMessage.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                exceptionMessage = errorMessage.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,')[1];
                //exceptionMessage = errorMessage.mid(0, (errorMessage.mid((errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length())).lastIndexOf(':'));
            }

            database.RollBack(sp);

            // Reset del custom setting
            try {
                delete cGestioneParcoCli;
            } catch(Exception ex) {
                database.RollBack(sp);

                exceptionTitle = 'ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione.';
                exceptionMessage  = ex.getMessage();
                errorMessage = ex.getMessage();
                if (exceptionMessage.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                    exceptionMessage = errorMessage.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,')[1];
                }

                //return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);

            }

           // return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE TRATTATIVA\'.', e);


            ApexPages.addMessage( new ApexPages.Message( ApexPages.Severity.ERROR,exceptionMessage));
            return null;

        }

        // Reset del custom setting
        try {
            delete cGestioneParcoCli;
        } catch(Exception ex) {
            database.RollBack(sp);



            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);

        }

        customNewTrattativeTrovate.clear();
        customNewTrattativeTrovate = customNewTrattativeNotToSave;
        if(customNewTrattativeTrovate.isEmpty()) {
            m = 'Nessuna trattativa rimanente per l\'FTC Dimissionario selezionato.';
            isTrattDim = true;
        } else {
            isTrattDim = false;
        }
        return null;
    }


    // Salva titolarità Opportunità
    public PageReference salvaTratt() {
        
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliOwner();
        
        SavePoint sp = database.setSavePoint();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 
        
        trattativeToSave = new List <Opportunity>();
        customTrattativeNotToSave = new List <CustomTrattative>();

        for(CustomTrattative tr : customTrattativeTrovate) {
            if(tr.sel == true) {
                tr.trattativa.OwnerId = IDftc;
                trattativeToSave.add(tr.trattativa);
            } else {
                customTrattativeNotToSave.add(tr);
            }            
        }
        
        // Salvataggio
        try {
            update trattativeToSave;
        } catch(Exception e) {            
            database.RollBack(sp);
            
            // Reset del custom setting
            try {
                delete cGestioneParcoCli; 
            } catch(Exception ex) {
                database.RollBack(sp);
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);
            }
            
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE OPPORTUNITA\'.', e);
        }

        // Reset del custom setting
        try {
            delete cGestioneParcoCli; 
        } catch(Exception ex) {
            database.RollBack(sp);
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE DEL CLIENTE. Rieseguire l\'operazione.', ex);
        }

        customTrattativeTrovate.clear();
        customTrattativeTrovate = customTrattativeNotToSave;
        if(customTrattativeTrovate.isEmpty()) {                   
            m = 'Nessuna opportunità rimanente per l\'FTC Dimissionario selezionato.';
            isTrattDim = true;               
        } else {                   
            isTrattDim = false;                                
        }
        return null;
    }

    // Salva FTC Destinatario in Team Vendite Trattative 'chiuse'
    public PageReference salvaTrattCh() {
        
        // Verifico che siano state selezionate delle Trattative da aggiornare
        isTrattDim = false;
        if(customTrattativeTrovate.isEmpty()) {
            m = 'ATTENZIONE: cercare le opportunità che si desidera aggiornare!';
            isTrattDim = true;
            return null;
        } else {
            Boolean selez = false;
            for(customTrattative tr : customTrattativeTrovate) {
                if(tr.sel == true) {
                    selez = true;
                }            
            }
            if(!selez) {
                m = 'ATTENZIONE: selezionare le opportunità che si desidera aggiornare!';
                isTrattDim = true;
                return null;
            }
        }
	
		SavePoint sp = database.setSavePoint();
		
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliOwner();
        
        //SavePoint sp = database.setSavePoint();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id; 

        // Ricavo le Trattative Chiuse in cui occorre inserire l'ftc Destinatario nel Team Vendite
        List<OpportunityTeamMember> trattChToSaveTeamMember = new List<OpportunityTeamMember>();
        List<Opportunity> trattChToSaveSel = new List<Opportunity>();
        for(customTrattative tr : customTrattativeTrovate) {
            if(tr.sel == true) {
                trattChToSaveSel.add(tr.trattativa);
            }            
        }

        // Ricavo i Team Vendite in cui l'Ftc Destinatario è già presente per le trattative selezionate
        List<OpportunityTeamMember> teamMemberExist = new List<OpportunityTeamMember>();
        teamMemberExist = [SELECT Id, OpportunityId FROM OpportunityTeamMember WHERE UserId = :IDftc AND OpportunityId IN :trattChToSaveSel]; 
        
        // Ricavo I Team Member da inserire
        Boolean findTm = false;
        List<OpportunityTeamMember> teamMemberToSave = new List<OpportunityTeamMember>();
        for(Opportunity opp : trattChToSaveSel) {
            findTm = false;
            for(OpportunityTeamMember oppTm : teamMemberExist) {
                if(opp.Id == oppTm.OpportunityId) {
                    findTm = true;
                }
            } 
            if(!findTm) {
                OpportunityTeamMember oppTmToSave = new OpportunityTeamMember();
                oppTmToSave.OpportunityId = opp.Id;
                oppTmToSave.TeamMemberRole = 'FTC Team Azione';
                oppTmToSave.UserId = IDftc;
                teamMemberToSave.add(oppTmToSave);
            }        
        }
        
        // Inserisco i nuovi Team Member
        if(!teamMemberToSave.isEmpty()) {
            try {
                insert teamMemberToSave;
            } catch(Exception e) {            
                database.RollBack(sp);
	
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO OPPORTUNITA\' CHIUSE. Rieseguire l\'operazione.', ex);
                }*/
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO OPPORTUNITA\' CHIUSE [2].', e);
            }
        }
        
        // Reset del custom setting
        try {
            delete cGestioneParcoCli; 
        } catch(Exception ex) {
            database.RollBack(sp);
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO OPPORTUNITA\' CHIUSE. Rieseguire l\'operazione.', ex);
        }
        
        // Ricarico le trattative esistenti
        findTrattCh();
        return null;
    }
    
    private static GestioneParcoClienti__c getcGestioneParcoCliOwner() {
        GestioneParcoClienti__c cGestioneParcoCli = new GestioneParcoClienti__c();
        List<GestioneParcoClienti__c> gpOldList = [
                SELECT Id, setupOwnerId, flag_disattiva_trigger_e_reg_conv__c
                FROM GestioneParcoClienti__c
                WHERE setupOwnerId = :UserInfo.getUserId()
        ];
        
        if (!gpOldList.isEmpty()) {
            gpOldList[0].flag_disattiva_trigger_e_reg_conv__c = true;
            gpOldList[0].ChangeOwner__c = true;
            update gpOldList[0];
        } else {
            cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c = true;
            cGestioneParcoCli.ChangeOwner__c = true;
            cGestioneParcoCli.setupOwnerId = UserInfo.getUserId();
            insert cGestioneParcoCli;
        }
        return cGestioneParcoCli;
    }
    
    // Salva titolarità Progetti
    public PageReference salvaPrg() {
	
		SavePoint sp = database.setSavePoint();
		
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();
		
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id; 
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;               
        progettiToSave = new List <Z_Progetto__c>();
        customProgettiNotToSave = new List <CustomProgetti>();
        
        // Ricavo i Progetti da aggiornare e aggiorno il TITOLARE con il Dest
        for(CustomProgetti pr : customProgettiTrovati) {
            if(pr.sel == true) {
                pr.progetto.OwnerId = IDftc;
                progettiToSave.add(pr.progetto);
            } else {
                customProgettiNotToSave.add(pr);
            }            
        }
        try {
            update progettiToSave;
        } catch(Exception e) {            
            database.RollBack(sp);
	
			/* 26/09/2022:ABorsani:commented since data are rolled back
            // Reset del custom setting
            try {
                delete cGestioneParcoCli; 
            } catch(Exception ex) {
                database.RollBack(sp);
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE PROGETTI. Rieseguire l\'operazione.', ex);
            }*/
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE PROGETTI.', e);
        }

        // Essendo i trigger disabilitati aggiorno il TEAM AZIONE aggiungendo il nuovo Player o modificandone 
        // il ruolo se già presente
        List<Z_Team_Azione__c> lTaDim = new List<Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTaDest = new List<Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTaDestToDel = new List<Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTaDimToSave = new List<Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTaDimToAdd = new List<Z_Team_Azione__c>();
        lTaDim = [SELECT Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, IsDeleted, Id
                  FROM Z_Team_Azione__c
                  WHERE Z_Progetto__c IN :progettiToSave AND IsDeleted = FALSE];
        
        // Se è già presente il Dest nel TEAM lo cancello
        for(Z_Team_Azione__c taDest : lTaDim) {
            if(taDest.Z_Utente__c == IDftc) {
                lTaDestToDel.add(taDest);   
            }   
        }       
        try {
            delete lTaDestToDel;
        } catch(Exception e) {            
            database.RollBack(sp);
	
			/* 26/09/2022:ABorsani:commented since data are rolled back
            // Reset del custom setting
            try {
                delete cGestioneParcoCli; 
            } catch(Exception ex) {
                database.RollBack(sp);
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE PROGETTI. Rieseguire l\'operazione.', ex);
            }*/
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI [0].', e);
        }

        // Ricalcolo i Dim per escludere quelli eventualmente appena cancellati
        lTaDim = [SELECT Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, IsDeleted, Id FROM Z_Team_Azione__c
                  WHERE Z_Progetto__c IN :progettiToSave AND IsDeleted = FALSE];
                          
        // Se è presente sostituisco l'utente Dim nei progetti selezionati con il Dest e lo metto PLAYER
        for(Z_Team_Azione__c ta : lTaDim) {       
            if(ta.Z_Utente__c == IDftcDim) { 
                ta.Z_Utente__c = IDftc;
                ta.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_PLAYER;
            }
            lTaDimToSave.add(ta);
        }       
        try {
            update lTaDimToSave;
        } catch(Exception e) {            
            database.RollBack(sp);
	
			/* 26/09/2022:ABorsani:commented since data are rolled back
            // Reset del custom setting
            try {
                delete cGestioneParcoCli; 
            } catch(Exception ex) {
                database.RollBack(sp);
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE PROGETTI. Rieseguire l\'operazione.', ex);
            }*/
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI [1].', e);
        }
        
        // Se nei progetti selezionati aggiornati non è presente il nuovo PLAYER allora lo aggiungo
        lTaDest = [SELECT Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, IsDeleted, Id FROM Z_Team_Azione__c
                   WHERE Z_Progetto__c IN :progettiToSave AND IsDeleted = FALSE];
        for(Z_Progetto__c prg : progettiToSave) {
            Boolean find_player = false;
            for(Z_Team_Azione__c ta : lTaDest) {
                if(prg.Id == ta.Z_Progetto__c) {
                    if(ta.Z_Ruolo_Venditore__c == Cost.TEAM_AZIONE_PLAYER)
                        find_player = true; 
                }
            }
            if(!find_player) {
                Z_Team_Azione__c taz = new Z_Team_Azione__c();
                taz.Z_Utente__c = prg.OwnerId;
                taz.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_PLAYER;
                taz.Z_Progetto__c = prg.Id;
                lTaDimToAdd.add(taz);   
            }           
        }
        try {
            insert lTaDimToAdd;
        } catch(Exception e) {            
            database.RollBack(sp);
	
			/* 26/09/2022:ABorsani:commented since data are rolled back
            // Reset del custom setting
            try {
                delete cGestioneParcoCli; 
            } catch(Exception ex) {
                database.RollBack(sp);
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE PROGETTI. Rieseguire l\'operazione.', ex);
            }*/
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI [2].', e);
        }
        
        // Reset del custom setting
        try {
            delete cGestioneParcoCli; 
        } catch(Exception ex) {
            database.RollBack(sp);
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TITOLARE PROGETTI. Rieseguire l\'operazione.', ex);
        }
        
        customProgettiTrovati.clear();
        customProgettiTrovati = customProgettiNotToSave;
        if(customProgettiTrovati.isEmpty()) {                   
            m = 'Nessun progetto rimanente per l\'FTC Dimissionario selezionato.';                   
            isPrgDim = true;               
        } else {                   
            isPrgDim = false;                                
        }

        return null;    
    }
    
    // Salva Team Azione
    public PageReference salvaTeamAz() {
	
		SavePoint sp = database.setSavePoint();
		
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();
		
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;              
        teamAzToSave = new List <Z_Team_Azione__c>();
        customTeamAzNotToSave = new List <CustomTeamAzione>();

        // Ricavo i Team Azione esistenti del Destinatario per gli stessi Progetti
        List<Z_Team_Azione__c> lTAzEsistenti = new List <Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lLocalTAzToDel = new List <Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTAzToDel = new List <Z_Team_Azione__c>();
        String query;
        query = 'Select Name , Id, Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c, Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c ';
        query += 'From Z_Team_Azione__c Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
        query += 'Z_Utente__r.Id = '+'\''+IDftc+'\' and ';
        query += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';            
        lTAzEsistenti = database.query(query); 

        // Giro sui TAz selezionati del Dimissionario
        for(CustomTeamAzione ta : customTeamAzTrovati) {
            if(ta.sel == true) {
                
                // Se il Dest è già presente nei TAz scorro questi
                if(!lTAzEsistenti.IsEmpty()) {
                    lLocalTAzToDel.clear();
                    for(Z_Team_Azione__c taz : lTAzEsistenti) {
                        
                        // Considero solo il Dest per lo stesso PRG del Dim selezionato
                        // Se il Dest esiste già allora elimino il Dim
                        if(ta.teamAz.Z_Progetto__c == taz.Z_Progetto__c) {
                            lLocalTAzToDel.add(ta.teamAz);
                        }

                    }
                    
                    // Se il Dest non esiste già nel PRG del Dim selezionato allora sostituisco il Dim con il Dest
                    if(lLocalTAzToDel.IsEmpty()) {
                        ta.teamAz.Z_Utente__c = IDftc;
                        teamAzToSave.add(ta.teamAz);    
                    } else {
                        for(Z_Team_Azione__c tazDel : lLocalTAzToDel) {
                            lTAzToDel.add(tazDel);
                        }
                    }
                    
                } else {
                    // Se il Dest non esiste in nessun tAz allora lo sostituisco al Dim senza farmi problemi
                    ta.teamAz.Z_Utente__c = IDftc;
                    teamAzToSave.add(ta.teamAz);
                }               
            } else {
                // Carico la lista dei non selezionati per aggiornare l'elenco dopo il salvataggio
                customTeamAzNotToSave.add(ta);
            }            
        }
        
        // Aggiorno i Venditori Associati dei Clienti Coinvolti corrispondenti
        List<Z_Clienti_Coinvolti__c> lClCoinvEsistenti = new List <Z_Clienti_Coinvolti__c>();
        List<Z_Clienti_Coinvolti__c> lClCoinvToSave = new List <Z_Clienti_Coinvolti__c>();
        query = 'Select Z_Utente__c, Z_Titolare_Cliente__c, Z_Ruolo_Cliente__c, Z_Progetto__c, Name, Id From Z_Clienti_Coinvolti__c ';
        query += 'Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
        query += 'Z_Utente__r.Id = '+'\''+IDftcDim+'\' and ';
        query += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';
        lClCoinvEsistenti = database.query(query);          
        if(!lClCoinvEsistenti.IsEmpty()) {
            for(CustomTeamAzione ta : customTeamAzTrovati) {
                if(ta.sel == true) {
                    for(Z_Clienti_Coinvolti__c cc : lClCoinvEsistenti) {
                        if(ta.teamAz.Z_Progetto__c == cc.Z_Progetto__c) {
                            cc.Z_Utente__c = IDftc;
                            lClCoinvToSave.add(cc); 
                        }   
                    }   
                }
            }
        }
        
        // Salvataggio
        if(!teamAzToSave.IsEmpty()) {
            try {
                update teamAzToSave;
            } catch(Exception e) {            
                database.RollBack(sp);
                
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI. Rieseguire l\'operazione.', ex);
                }
				 */
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI.', e);
            }
        }
        if(!lTAzToDel.IsEmpty()) {
            try {
                delete lTAzToDel;
            } catch(Exception e) {            
                database.RollBack(sp);
	
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI. Rieseguire l\'operazione.', ex);
                }
				 */
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI.', e);
            }
        }
        if(!lClCoinvToSave.IsEmpty()) {
            try {
                update lClCoinvToSave;
            } catch(Exception e) {            
                database.RollBack(sp);
	
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI. Rieseguire l\'operazione.', ex);
                }*/
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI.', e);
            }   
        }
        
        // Reset del custom setting
        try {
            delete cGestioneParcoCli; 
        } catch(Exception ex) {
            database.RollBack(sp);
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI. Rieseguire l\'operazione.', ex);
        }
        
        customTeamAzTrovati.clear();
        customTeamAzTrovati = customTeamAzNotToSave;
        if(customTeamAzTrovati.isEmpty()) {                   
            m = 'Nessun Team Azione rimanente per l\'FTC Dimissionario selezionato.';                   
            isPrgDim = true;               
        } else {                   
            isPrgDim = false;                                
        }
                                
        return null;    
    }

    // Elimina Team Azione
    public PageReference eliminaTeamAz() {
	
		SavePoint sp = database.setSavePoint();
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();
        
        //SavePoint sp = database.setSavePoint();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        teamAzToDel = new List <Z_Team_Azione__c>();
        customTeamAzNotToDel = new List <CustomTeamAzione>();
        
        for(CustomTeamAzione ta : customTeamAzTrovati) {
            if(ta.sel == true) {
                if(ta.teamAz.Z_Ruolo_Venditore__c == Cost.TEAM_AZIONE_PLAYER) {
                    m = 'ATTENZIONE: deselezionare il Team Azione '+ta.teamAz.Name+' perché non è possibile eliminare dal Team il Player della scheda progetto!';
                    isPrgDim = true;
                    return null;    
                }
                teamAzToDel.add(ta.teamAz); 
            } else {
                customTeamAzNotToDel.add(ta);
            }        
        }       

        // Aggiorno i Venditori Associati dei Clienti Coinvolti corrispondenti sostituendoli con il titolare del progetto
        List<Z_Clienti_Coinvolti__c> lClCoinvEsistenti = new List <Z_Clienti_Coinvolti__c>();
        List<Z_Clienti_Coinvolti__c> lClCoinvToSave = new List <Z_Clienti_Coinvolti__c>();
        String query;
        query = 'Select Z_Utente__c, Z_Titolare_Cliente__c, Z_Ruolo_Cliente__c, Z_Progetto__c, Name, Id, Z_Progetto__r.OwnerId From Z_Clienti_Coinvolti__c ';
        query += 'Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
        query += 'Z_Utente__r.Id = '+'\''+IDftcDim+'\' and ';
        query += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';
        lClCoinvEsistenti = database.query(query);          
        if(!lClCoinvEsistenti.IsEmpty()) {
            for(CustomTeamAzione ta : customTeamAzTrovati) {
                if(ta.sel == true) {
                    for(Z_Clienti_Coinvolti__c cc : lClCoinvEsistenti) {
                        if(ta.teamAz.Z_Progetto__c == cc.Z_Progetto__c) {
                            cc.Z_Utente__c = cc.Z_Progetto__r.OwnerId;
                            lClCoinvToSave.add(cc); 
                        }   
                    }   
                }
            }
        }

        // Cancellazione e Aggiornamento Clienti Coinvolti
        if(!teamAzToDel.isEmpty()) {
            try {
                delete teamAzToDel;             
            } catch(Exception e) {        
                database.RollBack(sp);
	
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM AZIONE. Rieseguire l\'operazione.', ex);
                }*/
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM AZIONE.', e);
            }       
        }
        if(!lClCoinvToSave.IsEmpty()) {
            try {
                update lClCoinvToSave;
            } catch(Exception e) {            
                database.RollBack(sp);
	
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI. Rieseguire l\'operazione.', ex);
                }*/
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI.', e);
            }
        }
        
        customTeamAzTrovati.Clear();
        customTeamAzTrovati = customTeamAzNotToDel;
        if(customTeamAzTrovati.isEmpty()) {                   
            m = 'Nessun Team Azione rimanente per l\'FTC Dimissionario selezionato.';                   
            isPrgDim = true;               
        } else {                   
            isPrgDim = false;                                
        }
        
        // Reset del custom setting
        try {
            delete cGestioneParcoCli; 
        } catch(Exception ex) {
            database.RollBack(sp);
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM AZIONE. Rieseguire l\'operazione.', ex);
        }
        
        return null;    
    }

    // Salva Clienti Coinvolti
    public PageReference salvaClCoinv() {
	
		SavePoint sp = database.setSavePoint();
		
        // Alzo il flag che blocca trigger e regole di convalida su Clienti e Nominativi, Progetti, TAz e Clienti Coinvolti
        // ed imposto l'ID dell'utente per cui deve valere questa regola operativa
        GestioneParcoClienti__c cGestioneParcoCli = getcGestioneParcoCliBase();
        
        //SavePoint sp = database.setSavePoint();
        String ftcCode = selectedFTCDim.substring(0,selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = userIdByFtcCode.get(ftcCode).Id;
        String ftcCodeDest = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();       
        String IDftc = userIdByFtcCode.get(ftcCodeDest).Id;       
        
        clCoinvToSave = new List <Z_Clienti_Coinvolti__c>();
        customClCoinvNotToSave = new List <CustomClientiCoinvolti>();
        
        // Sostituisco il Venditore Associato e/o il Titolare dimissionario con il destinatario
        for(CustomClientiCoinvolti cc : customClCoinvTrovati) {
            if(cc.sel == true) {
                if(cc.clCoinv.Z_Utente__c == IDftcDim) {
                    cc.clCoinv.Z_Utente__c = IDftc; 
                }
                if(cc.clCoinv.Z_Titolare_Cliente__c == IDftcDim) {
                    cc.clCoinv.Z_Titolare_Cliente__c = IDftc;
                }
                clCoinvToSave.add(cc.clCoinv);              
            } else {
                customClCoinvNotToSave.add(cc);
            }            
        }
        
        // Salvo i clienti coinvolti
        if(!clCoinvToSave.IsEmpty()) {
            try {
                System.debug('§§§ES: '+clCoinvToSave);
                update clCoinvToSave;
            } catch(Exception e) {            
                database.RollBack(sp);
                
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI. Rieseguire l\'operazione.', ex);
                }
				 */
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI.', e);
            }
        }
                
        // Aggiorno l'FTC Dim con il Dest in Team Azione se è già presente oppure aggiungo il Dest
        List<Z_Team_Azione__c> lTeamAzDimEsistenti = new List <Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTeamAzDestEsistenti = new List <Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTeamAzToSave = new List <Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTeamAzToDel = new List <Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lTazDest = new List<Z_Team_Azione__c>();
        
        String queryTAz;
        queryTAz = 'Select Name , Id, Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Z_Progetto__r.OwnerId, Z_Progetto__r.Z_Stato_dell_Opportunit__c, Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c, Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c ';
        queryTAz += 'From Z_Team_Azione__c Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
        queryTAz += 'Z_Utente__r.Id = '+'\''+IDftcDim+'\' and ';
        queryTAz += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';            
        lTeamAzDimEsistenti = database.query(queryTAz);   
           
        String queryTAzDest;
        queryTAzDest = 'Select Name , Id, Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Z_Progetto__r.OwnerId, Z_Progetto__r.Z_Stato_dell_Opportunit__c, Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c, Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c ';
        queryTAzDest += 'From Z_Team_Azione__c Where Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\'CHIUSA'+'\' and ';
        queryTAzDest += 'Z_Utente__r.Id = '+'\''+IDftc+'\' and ';
        queryTAzDest += 'Z_Progetto__r.OwnerId != '+'\''+IDftcDim+'\' Order By Z_Progetto__r.Name, Name';            
        lTeamAzDestEsistenti = database.query(queryTAzDest); 
        
        // Se esiste il Dim
        if(!lTeamAzDimEsistenti.IsEmpty()) {
            
            // Scorro i TAz dei soli clienti coinvolti aggiornati
            for(Z_Clienti_Coinvolti__c cc : clCoinvToSave) {
                Boolean existDim = false;
                for(Z_Team_Azione__c ta : lTeamAzDimEsistenti) {
                    
                    // Solo se in Taz esiste il Dim...
                    if(cc.Z_Progetto__c == ta.Z_Progetto__c) { 
                        existDim = true;
                        if(!lTeamAzDestEsistenti.IsEmpty()) {
                            Boolean existDest = false;
                            for(Z_Team_Azione__c taz : lTeamAzDestEsistenti) {

                                // Se esiste già il Dest cancello il Dim
                                if(taz.Z_Progetto__c == ta.Z_Progetto__c) {
                                    lTeamAzToDel.add(ta);
                                    existDest = true;
                                }   
                            }
                            if(!existDest) {
                                // Se il Dest non esiste lo sostituisco al Dim
                                ta.Z_Utente__c = IDftc;
                                lTeamAzToSave.add(ta);  
                            }
                        } else {
                            // Se il Dest non esiste lo sostituisco al Dim
                            ta.Z_Utente__c = IDftc;
                            lTeamAzToSave.add(ta);
                        }                       
                    }           
                }
                // Se il Dim aggiornato nei clienti coinvolti non esiste in TAz inserisco il Dest
                if(!existDim) {
                    Z_Team_Azione__c taD = new Z_Team_Azione__c();
                    taD.Z_Utente__c = IDftc;
                    taD.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_TEAM;
                    taD.Z_Progetto__c = cc.Z_Progetto__c;
                    lTazDest.add(taD);  
                }
            }
        } else {
            // Se non esiste il Dim aggiungo il Dest nei progetti coinvolti in cui il Dest non esiste           
            // Scorro i TAz dei soli clienti coinvolti aggiornati
            for(Z_Clienti_Coinvolti__c cc : clCoinvToSave) {

                // Dove non esiste Dest lo aggiungo
                if(!lTeamAzDestEsistenti.IsEmpty()) {
                    Boolean existDest = false;  
                    for(Z_Team_Azione__c taz : lTeamAzDestEsistenti) {  
                        if(cc.Z_Progetto__c == taz.Z_Progetto__c) {
                            existDest = true;   
                        }   
                    }
                    if(!existDest) {
                        Z_Team_Azione__c taD = new Z_Team_Azione__c();
                        taD.Z_Utente__c = IDftc;
                        taD.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_TEAM;
                        taD.Z_Progetto__c = cc.Z_Progetto__c;
                        lTazDest.add(taD);  
                    }
                } else {
                    // Aggiungo Dest per tutti i clienti coinvolti
                    Z_Team_Azione__c taD = new Z_Team_Azione__c();
                    taD.Z_Utente__c = IDftc;
                    taD.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_TEAM;
                    taD.Z_Progetto__c = cc.Z_Progetto__c;
                    lTazDest.add(taD);  
                }
            }
        }  
       
        // Salvataggi Team Azione
        if(!lTeamAzToSave.IsEmpty()) {
            try {
                update lTeamAzToSave;
            } catch(Exception e) {            
                database.RollBack(sp);
	
				/* 26/09/2022:ABorsani:commented since data are rolled back
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI. Rieseguire l\'operazione.', ex);
                }
				 */
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI.', e);
            }
        }
        if(!lTeamAzToDel.IsEmpty()) {
            try {
                delete lTeamAzToDel;
            } catch(Exception e) {            
                database.RollBack(sp);
                
				/*
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM AZIONE PROGETTI. Rieseguire l\'operazione.', ex);
                }
                */
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN CANCELLAZIONE TEAM AZIONE PROGETTI.', e);
            }
        }  
        if(!lTazDest.IsEmpty()) {
            try {
                insert lTazDest;
            } catch(Exception e) {            
                database.RollBack(sp);
                
				/*
                // Reset del custom setting
                try {
                    delete cGestioneParcoCli; 
                } catch(Exception ex) {
                    database.RollBack(sp);
                    return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI. Rieseguire l\'operazione.', ex);
                }*/
				
                return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO TEAM AZIONE PROGETTI.', e);
            }
        }
                
        // Reset del custom setting
        try {
            delete cGestioneParcoCli; 
        } catch(Exception ex) {
            database.RollBack(sp);
            return SystemMessage.controllerError('ATTENZIONE: ERRORE IN AGGIORNAMENTO CLIENTI COINVOLTI PROGETTI. Rieseguire l\'operazione.', ex);
        }
        
        customClCoinvTrovati.clear();
        customClCoinvTrovati = customClCoinvNotToSave;
        if(customClCoinvTrovati.isEmpty()) {                   
            m = 'Nessun Cliente Coinvolto rimanente per l\'FTC Dimissionario selezionato.';                   
            isPrgDim = true;               
        } else {                   
            isPrgDim = false;                                
        }
                
        return null;
    }

    // Seleziono tutte le trattative
    public PageReference selTutteNewTratt() {
        isNotCliActive = false;
        if(!customNewTrattativeTrovate.isEmpty()) {
            for(CustomNewTrattative ct: customNewTrattativeTrovate)
                ct.sel = true;
        }
        return null;
    }

    // Deseleziono tutte le trattative
    public PageReference deselTutteNewTratt() {
        isNotCliActive = false;
        if(!customNewTrattativeTrovate.isEmpty()) {
            for(CustomNewTrattative ct: customNewTrattativeTrovate)
                ct.sel = false;
        }
        return null;
    }

    // Seleziono tutte le trattative
    public PageReference selTutteTratt() {
        isNotCliActive = false; 
        if(!customTrattativeTrovate.isEmpty()) {
            for(CustomTrattative ct: customTrattativeTrovate)
                ct.sel = true;                     
        }
        return null;
    }

    // Deseleziono tutte le trattative
    public PageReference deselTutteTratt() {
        isNotCliActive = false;
        if(!customTrattativeTrovate.isEmpty()) {
            for(CustomTrattative ct: customTrattativeTrovate)
                ct.sel = false;                     
        }
        return null;
    }

    // Seleziono tutti i progetti
    public PageReference selTuttiPrg() {
        isNotCliActive = false; 
        if(!customProgettiTrovati.isEmpty()) {
            for(CustomProgetti cp: customProgettiTrovati)
                cp.sel = true;                     
        }
        return null;
    }

    // Deseleziono tutti i progetti
    public PageReference deselTuttiPrg() {
        isNotCliActive = false;
        if(!customProgettiTrovati.isEmpty()) {
            for(CustomProgetti cp: customProgettiTrovati)
                cp.sel = false;                     
        }
        return null;
    }

    // Seleziono tutti i Team Azione
    public PageReference selTuttiTAz() {
        isNotCliActive = false; 
        if(!customTeamAzTrovati.isEmpty()) {
            for(CustomTeamAzione ta: customTeamAzTrovati)
                ta.sel = true;                     
        }
        return null;
    }

    // Deseleziono tutti i Team Azione
    public PageReference deselTuttiTAz() {
        isNotCliActive = false;
        if(!customTeamAzTrovati.isEmpty()) {
            for(CustomTeamAzione ta: customTeamAzTrovati)
                ta.sel = false;                     
        }
        return null;
    }

    // Seleziono tutti i Clienti Coinvolti
    public PageReference selTuttiClCoinv() {
        isNotCliActive = false; 
        if(!customClCoinvTrovati.isEmpty()) {
            for(CustomClientiCoinvolti cc: customClCoinvTrovati)
                cc.sel = true;                     
        }
        return null;
    }

    // Deseleziono tutti i Clienti Coinvolti
    public PageReference deselTuttiClCoinv() {
        isNotCliActive = false;
        if(!customClCoinvTrovati.isEmpty()) {
            for(CustomClientiCoinvolti cc: customClCoinvTrovati)
                cc.sel = false;                     
        }
        return null;
    }
        
    // Gestione checkBox
    public void gestioneCheckBox() {
        if(inputCheckName == 'checkRiassTeamCli') {
            riassegnaTeamCli = true;
            eliminaTeamCli = false; 
        } else if(inputCheckName == 'checkElimTeamCli') {
            riassegnaTeamCli = false;
            eliminaTeamCli = true;              
        } else if(inputCheckName == 'checkRiassTeamVend') {
            riassegnaTeamVendite = true;
            eliminaTeamVendite = false; 
            aggiungiTeamVendite = false;
        } else if(inputCheckName == 'checkElimTeamVend') {
            riassegnaTeamVendite = false;
            eliminaTeamVendite = true;
            aggiungiTeamVendite = false;    
        } else if(inputCheckName == 'checkAggTeamVend') {
            riassegnaTeamVendite = false;
            eliminaTeamVendite = false;
            aggiungiTeamVendite = true; 
        }
    }

    // Svuoto l'elenco dei clienti selezionati
    public PageReference svuota() {
        isNotCliActive = false;
        if(!customClientiSelezionati.isEmpty()) {
            customClientiSelezionati.clear();
            SetId.clear();
            find();
        }
        return null;
    }

    // Reset filtri di ricerca
    public PageReference resetFiltriRicerca() {
        ragSociale='';
        macrocategoria='';
        city='';
        prov='';
        return null;
    }
    
    // Resetta tutto e abilita la scelta di un nuovo ftc
    public PageReference changeFtc() {
        svuota();
        resetFiltriRicerca();
        isChangeFtc = false;
        isFindCli = false;
        isSelectedFtc = false;
        currPositionAcc = 0;                        
        accFilter='Tutto';
        return null;
    }
    
    // * **************************************** Verifiche ******************************************* *
    public PageReference resetVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false; 
        isFindVerifiche = false;  
        numAcc = 0;
        numAccTM = 0;   
        numPrg = 0;
        numPrgCC = 0;
        numPrgTAz = 0;
        numTratt = 0;
        numTrattCh = 0;
        numTeamVendTratt = 0; 
        return null;
    }
    public PageReference findCliVerifiche() {
        isFindCliVerifiche = true;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = false;   
        
        // Cerco i clienti di cui l'FTC selezionato è titolare
        isCliV = false;    
        String stato;   
        List<Account> lAcc = new List<Account>();
        customClientiTrovati = new List <CustomAccount>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        // Roberto 18/06/2018
        //lAcc = [Select Z_IDCliente__c, Name, Id, Z_Macrocategoria__c, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, RecordTypeId, Z_Stato_Cliente__c 
        //        From Account Where OwnerId = :userFTC.Id Order By Name];
        lAcc = [SELECT Z_IDCliente__c, Name, Id, Z_Macrocat__c, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, RecordTypeId, Z_Stato_Cliente__c
                FROM Account WHERE OwnerId = :userFTC.Id ORDER BY Name];
            
        if(lAcc.isEmpty()) {
            isCliV = true;
            messV = 'Non esistono Clienti di cui l\'FTC selezionato è titolare';
        } else {
            
            for(Account acc: lAcc) {
                if(acc.Z_Stato_Cliente__c == Cost.cliNonAttivo) {
                    stato = 'NON ATTIVO';
                } else {
                    if(acc.RecordTypeId == Cost.RECORD_TYPE_WEA) {
                        stato = 'VARIAZIONE WEA';
                    } else {
                        stato = 'ATTIVO';
                    }
                }                      
                customClientiTrovati.add(new CustomAccount(false,acc,stato));
            }           
        }
        return null;
    }
    public PageReference findCliTeamVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = true;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = false;   
        
        // Cerco i clienti in cui l'FTC è presente nel Team Clienti
        isCliTeamV = false;
        String stato;
        customClientiTrovati = new List <CustomAccount>();
        lTmemb = new List <AccountTeamMember>();
        List<AccountTeamMember> lAccTeamMemb = new List<AccountTeamMember>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        // Roberto 18/06/2018
        //lAccTeamMemb = [Select UserId, TeamMemberRole, Id, AccountId, Account.Name,
        //                Account.Z_IDCliente__c, Account.Id, Account.Z_Macrocategoria__c, Account.BillingStreet, Account.BillingState, Account.BillingPostalCode, 
        //                Account.BillingCountry, Account.BillingCity, Account.RecordTypeId, Account.Z_Stato_Cliente__c 
        //                From AccountTeamMember
        //                Where UserId = :userFTC.Id];
                        
        lAccTeamMemb = [SELECT UserId, TeamMemberRole, Id, AccountId, Account.Name,
                        Account.Z_IDCliente__c, Account.Id, Account.Z_Macrocat__c, Account.BillingStreet, Account.BillingState, Account.BillingPostalCode, 
                        Account.BillingCountry, Account.BillingCity, Account.RecordTypeId, Account.Z_Stato_Cliente__c 
                        FROM AccountTeamMember
                        WHERE UserId = :userFTC.Id];
        if(lAccTeamMemb.isEmpty()) {
            isCliTeamV = true;
            messV = 'Non esistono Clienti in cui l\'FTC selezionato è presente nel Team';
        } else {        
            lTmemb = lAccTeamMemb;          
        }
        return null;
    }
    public PageReference findPrgVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = true;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = false;   
        
        // Cerco i progetti NON CHIUSI di cui l'FTC è titolare
        isPrgV = false;
        List<Z_Progetto__c> lPrg = new List<Z_Progetto__c>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        customProgettiTrovati = new List <CustomProgetti>();
        
        lPrg = [SELECT Z_ID_Opportunit__c, Z_Tipo_di_Opportunita__c, Z_ID_Cliente__c, Z_Account__r.Name, Z_Account__r.BillingState,
                Z_Account__r.BillingCity, Z_Account__c, OwnerId, Name, Id, Z_Stato_dell_Opportunit__c, Z_citta__c, Z_Provincia__c, Z_Nazione__c
                FROM Z_Progetto__c
                WHERE Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO AND OwnerId = :userFTC.Id
                ORDER BY Z_Account__r.Name, Name];
                    
        if(lPrg.isEmpty()) {
            isPrgV = true;
            messV = 'Non esistono Progetti di cui l\'FTC selezionato è titolare';
        } else {
            for(Z_Progetto__c prg : lPrg) {
                customProgettiTrovati.add(new CustomProgetti(false,prg));
            }
        }
        return null;
    }
    public PageReference findPrgCoinvTeamVerifiche() {      
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = true;
        isFindVerifiche = false;   
    
        // Cerco i progetti NON CHIUSI in cui l'FTC è titolare/venditore associato di un cliente coinvolto
        // MA NON SIA IL TITOLARE DEL PROGETTO
        isPrgCoinvV = false;
        lCliCoinv = new List<Z_Clienti_Coinvolti__c>();
        List<Z_Clienti_Coinvolti__c> lPrgCC = new List<Z_Clienti_Coinvolti__c>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        // Roberto 07/04/2017 per dismissione campo referente
        //lPrgCC = [Select Z_Utente__c, Z_Titolare_Cliente__c, Z_Referente__c, Z_Progetto__c, Z_Account__c, Name, Id, Z_Ruolo_Cliente__c,
        lPrgCC = [SELECT Z_Utente__c, Z_Titolare_Cliente__c, Z_Progetto__c, Z_Account__c, Name, Id, Z_Ruolo_Cliente__c,
                  Z_Account__r.Name, Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c, 
                  Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c  
                  FROM Z_Clienti_Coinvolti__c
                  WHERE Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                  AND (Z_Utente__c = :userFTC.Id OR Z_Titolare_Cliente__c = :userFTC.Id)
                  AND Z_Progetto__r.OwnerId != :userFTC.Id];
        if(lPrgCC.isEmpty()) {
            isPrgCoinvV = true;
            messV = 'Non esistono Progetti in cui l\'FTC selezionato è titolare/venditore associato di un Cliente Coinvolto';
        } else {
            lCliCoinv = lPrgCC;     
        }
        
        // Cerco i progetti NON CHIUSI in cui l'FTC è presente nel Team Azione
        // MA NON SIA IL TITOLARE DEL PROGETTO
        isPrgTeamAzV = false;
        lTAz = new List<Z_Team_Azione__c>();
        List<Z_Team_Azione__c> lPrgTAz = new List<Z_Team_Azione__c>();
        lPrgTAz = [SELECT Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, IsDeleted, Id, Name,
                   Z_Progetto__r.Name, Z_Progetto__r.Z_ID_Opportunit__c, Z_Progetto__r.Z_citta__c,
                   Z_Progetto__r.Z_Provincia__c, Z_Progetto__r.Z_Nazione__c
                   FROM Z_Team_Azione__c
                   WHERE Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                   AND Z_Utente__c = :userFTC.Id AND Z_Progetto__r.OwnerId != :userFTC.Id];
        if(lPrgTAz.isEmpty()) {
            isPrgTeamAzV = true;
            messV = 'Non esistono Progetti in cui l\'FTC selezionato è presente nel Team Azione';
        } else {
            lTAz = lPrgTAz;
        }
        
        return null;
    }
    public PageReference findTrattVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = true;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = false;   
        
        // Cerco le trattative 'aperte' di cui l'FTC è titolare
        isTrattV = false;
        List<Opportunity> lTratt = new List<Opportunity>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        customTrattativeTrovate = new List <CustomTrattative>();

        /*
        lTratt = [Select Name, Id, OwnerId, Z_IDtrattativa__c, Account.Name, Account.BillingCity, Z_Tipo_Negoziazione__c, Z_Tipo_MDN__c, Z_Val_Year_Dal__c, Z_Valido_dal__c From Opportunity 
                  Where Stagename IN ('Chiusa Vinta','Negoziazione') 
                  and Z_ErogazioneTerminata__c = false 
                  and Z_Trattativa_Chiusa__c = false 
                  and OwnerId = :userFTC.Id
                  Order By Account.Name, Name];

        BICSWT-334  - 20200714 -  modificata query di ricerca opty*/

        lTratt = [SELECT Name, Id, StageName, OwnerId, Z_IDtrattativa__c, Codice_Opportunita__c, Account.Name, Account.BillingCity, Z_Tipo_Negoziazione__c, Z_Tipo_MDN__c, Z_Val_Year_Dal__c, Z_Valido_dal__c FROM Opportunity
        WHERE Stagename IN ('Preventivazione','Negoziazione','Qualifica')
        AND OwnerId = :userFTC.Id
        ORDER BY Account.Name, Name];
        if(lTratt.isEmpty()) {
            isTrattV = true;
            messV = 'Non esistono Opportunità non Chiuse di cui l\'FTC selezionato è titolare';
        } else {
            for(Opportunity opp : lTratt) {
                customTrattativeTrovate.add(new CustomTrattative(false,false,opp));
            }           
        }
        return null;
    }
    public PageReference findTrattTeamVendVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = true;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = false;   
        
        // Cerco le trattative in cui l'FTC appartiene al Team Vendite
        isTrattTeamVendV = false;
        lOppTmemb = new List<OpportunityTeamMember>();
        List<OpportunityTeamMember> lOppTM = new List<OpportunityTeamMember>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        
        lOppTM = [SELECT UserId, TeamMemberRole, OpportunityId, Opportunity.Name, Opportunity.Z_IDtrattativa__c, Opportunity.StageName, Opportunity.Codice_Opportunita__c, User.Name
                  FROM OpportunityTeamMember
                  WHERE UserId = :userFTC.Id
                  AND Opportunity.StageName IN ('Preventivazione','Negoziazione','Qualifica')
                  AND Opportunity.OwnerId != :userFTC.Id
                  ORDER BY Opportunity.Name, User.Name ];
        
        if(lOppTM.isEmpty()) {
            isTrattTeamVendV = true;
            messV = 'Non esistono Opportunità non Chiuse in cui l\'FTC selezionato appartiene al Team Vendite';
        } else {
            lOppTmemb = lOppTM;
        }
        return null;
    }  
    public PageReference findTrattChiuseVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = true;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = false;
    
        // Cerco le trattative 'chiuse' di cui l'FTC è titolare
        isTrattV = false;
        List<Opportunity> lTratt = new List<Opportunity>();
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
        customTrattativeTrovate = new List <CustomTrattative>();
        system.debug('tratchiusa 3');
        lTratt = [SELECT Name, Id, OwnerId, Z_IDtrattativa__c, Codice_Opportunita__c, StageName, Account.Name, Account.BillingCity, Z_Tipo_Negoziazione__c, Z_Tipo_MDN__c,
                  Z_Val_Year_Dal__c, Z_Valido_dal__c, Z_Val_Year_Al__c, Z_Val_al__c 
                  FROM Opportunity
                  WHERE Stagename IN ('Chiusa','Revocata')
                  AND OwnerId = :userFTC.Id
                  ORDER BY Account.Name, Name];
        if(lTratt.isEmpty()) {
            isTrattV = true;
            messV = 'Non esistono Opportunità Chiuse di cui l\'FTC selezionato è titolare';
        } else {
            for(Opportunity opp : lTratt) {
                if(opp.Z_Val_Year_Dal__c != opp.Z_Val_Year_Al__c || String.valueOf(opp.Z_Valido_dal__c.year()) != String.valueOf(opp.Z_Val_al__c.year())) {
                    customTrattativeTrovate.add(new CustomTrattative(false,true,opp));
                } else
                    customTrattativeTrovate.add(new CustomTrattative(false,false,opp));
            }                       
        }        
        return null;
    } 
    public PageReference calcPresenzeInOggettiVerifiche() {
        isFindCliVerifiche = false;
        isFindCliTeamVerifiche = false;
        isFindTrattativeVerifiche = false;
        isFindTrattativeChiuseVerifiche = false;
        isFindTrattTeamVendVerifiche = false;
        isFindProgettiVerifiche = false;
        isFindPrgCoinvTeamVerifiche = false;
        isFindVerifiche = true;   
    
        String ftcCodeOrig = selectedFTC.substring(0,selectedFTC.indexOf('-',0)).trim();
        userFTC = userIdByFtcCode.get(ftcCodeOrig);
                        
        // Calcolo il numero dei Clienti di cui l'FTC è titolare
        List<Account> lNumAcc = new List<Account>();
        lNumAcc = [SELECT Id FROM Account WHERE OwnerId = :userFTC.Id];
        numAcc = 0;     
        if(lNumAcc.isEmpty()){
            numAcc = 0;
        } else {
            for(Account acc: lNumAcc) {
                numAcc++;
            }   
        }
        
        // Calcolo il numero dei Team Clienti in cui l'FTC è presente
        List<AccountTeamMember> lNumAccTeamMemb = new List<AccountTeamMember>();
        lNumAccTeamMemb = [SELECT Id FROM AccountTeamMember WHERE UserId = :userFTC.Id];
        numAccTM = 0;
        if(lNumAccTeamMemb.isEmpty()) {
            numAccTM = 0;
        } else {        
            for(AccountTeamMember accTM: lNumAccTeamMemb) {
                numAccTM++;
            }       
        }       
        
        // Calcolo il numero dei Progetti NON CHIUSI di cui l'FTC è titolare
        List<Z_Progetto__c> lNumPrg = new List<Z_Progetto__c>();
        lNumPrg = [SELECT Id FROM Z_Progetto__c
                   WHERE Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO AND OwnerId = :userFTC.Id];
        numPrg = 0;         
        if(lNumPrg.isEmpty()) {
            numPrg = 0;
        } else {
            for(Z_Progetto__c prg : lNumPrg) {
                numPrg++; 
            }
        }

        // Calcolo il numero dei Clienti Coinvolti in cui l'FTC è titolare/venditore associato
        // in progetti NON CHIUSI di cui NON è IL TITOLARE
        List<Z_Clienti_Coinvolti__c> lNumPrgCC = new List<Z_Clienti_Coinvolti__c>();
        lNumPrgCC = [SELECT Id FROM Z_Clienti_Coinvolti__c
                     WHERE Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                     AND (Z_Utente__c = :userFTC.Id OR Z_Titolare_Cliente__c = :userFTC.Id)
                     AND Z_Progetto__r.OwnerId != :userFTC.Id];
        numPrgCC = 0;
        if(lNumPrgCC.isEmpty()) {
            numPrgCC = 0;   
        } else {
            for(Z_Clienti_Coinvolti__c prgCC : lNumPrgCC) {
                numPrgCC++; 
            }   
        }
        
        // Calcolo il numero dei Team Azione in cui l'FTC è presente nei progetti NON CHIUSI
        // di cui NON è IL TITOLARE
        List<Z_Team_Azione__c> lNumPrgTAz = new List<Z_Team_Azione__c>();
        lNumPrgTAz = [SELECT Id FROM Z_Team_Azione__c
                   WHERE Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                   AND Z_Utente__c = :userFTC.Id AND Z_Progetto__r.OwnerId != :userFTC.Id];
        numPrgTAz = 0;
        if(lNumPrgTAz.isEmpty()) {
            numPrgTAz = 0;
        } else {
            for(Z_Team_Azione__c prgCC : lNumPrgTAz) {
                numPrgTAz++;    
            }
        }

        // Calcolo il numero delle trattative 'aperte' di cui l'FTC è titolare
        List<Opportunity> lNumTratt = new List<Opportunity>();
        lNumTratt = [SELECT Id FROM Opportunity
        WHERE Stagename IN ('Preventivazione','Negoziazione','Qualifica')
        AND OwnerId = :userFTC.Id];

        /*
        List<Trattativa__c> lNumTratt = new List<Trattativa__c>();
        lNumTratt = [Select Id From Trattativa__c
        Where Fase__c IN ('07','03')
        and Erogazione_Terminata__c = false
        and Trattativa_Chiusa__c = false
        and OwnerId = :userFTC.Id];*/
        //BICSWT-334 adeguamento da opty a trattativa

        numTratt = 0;
        if(lNumTratt.isEmpty()) {
            numTratt = 0;
        } else {
            for(Opportunity opp : lNumTratt) {
                numTratt++; 
            }           
        }
        
        // Calcolo il numero delle trattative 'chiuse' di cui l'FTC è titolare
        //BICSWT-334 adeguamento per trattativa
        system.debug('tratchiusa 4');
        List<Opportunity> lNumTrattCh = new List<Opportunity>();
        lNumTrattCh = [SELECT Id FROM Opportunity
                     WHERE Stagename IN ('Chiusa','Revocata')
                     AND OwnerId = :userFTC.Id];
        //BICSWT-334 adeguamento da opty a trattativa
        /*
        List<Trattativa__c> lNumTrattCh = new List<Trattativa__c>();
        lNumTrattCh = [Select Id From Trattativa__c
        Where Fase__c IN ('06')
        and Erogazione_Terminata__c = true
        and Trattativa_Chiusa__c = true
        and OwnerId = :userFTC.Id];*/
        numTrattCh = 0;
        if(lNumTrattCh.isEmpty()) {
            numTrattCh = 0;
        } else {
            for(Opportunity opp : lNumTrattCh) {
                numTrattCh++;
            }
        }

        // Calcolo il numero dei Team Vendite delle Trattative in cui l'FTC appartiene
        // ma NON è TITOLARE della Trattativa
        List<OpportunityTeamMember> lNumOppTM = new List<OpportunityTeamMember>();
        lNumOppTM = [SELECT Id FROM OpportunityTeamMember
                  WHERE UserId = :userFTC.Id
                  AND Opportunity.StageName IN ('Preventivazione','Negoziazione','Qualifica')
                  AND Opportunity.OwnerId != :userFTC.Id];
        numTeamVendTratt = 0;
        if(lNumOppTM.isEmpty()) {
            numTeamVendTratt = 0;
        } else {
            for(OpportunityTeamMember oppTM : lNumOppTM) {
                numTeamVendTratt++;
            }
        }

        isVerifiche = false;
        customNumVerifiche = new List<CustomVerifiche>();
        customNumVerifiche.add(new CustomVerifiche(numAcc,numAccTM,numTratt,numTeamVendTratt,numTrattCh,numPrg,numPrgCC,numPrgTAz));


        return null;
    }

    // Export in file xls delle Verifiche
    public PageReference exportVerifiche() {
        pageRegion_FTC = '/apex/exportVerifiche';
        return (new PageReference(pageRegion_FTC));
    }
    // ***************************************** Verifiche *** FINE *** **************************************

    // Garanzia superamento del Test
    public PageReference forTest() {
	
        return null;
    }

    public static Boolean isRunParcoClienti() {

        Boolean retValue = false;
        GestioneParcoClienti__c cGestioneParcoCli = GestioneParcoClienti__c.getInstance();
        System.debug('DebugisRunParcoClienti ' + cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c + ' ' + cGestioneParcoCli.setupOwnerId + ' ' + UserInfo.GetUserId());
        if(cGestioneParcoCli != null)
            if(cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c == true && cGestioneParcoCli.setupOwnerId == UserInfo.GetUserId())
                retValue = true;

        if(System.isBatch()) {
            retValue = true;
        }
        return retValue;
    }

     public class CustomTrattative {

        public Boolean sel{get; set;}
        public Boolean annoDoppio{get; set;}
        public Opportunity trattativa{get; set;}

        public CustomTrattative (Boolean selezionata, Boolean annoDalAl, Opportunity tratt) {

            trattativa = tratt;
            sel = selezionata;
            annoDoppio = annoDalAl;
        }
    }

    public class CustomNewTrattative {

        public Boolean sel{get; set;}
        public Boolean annoDoppio{get; set;}
        public Trattativa__c trattativa{get; set;}
        public String fase{get; set;}
        public String tipo{get; set;}
        public String modalita{get; set;}

        public CustomNewTrattative (Boolean selezionata, Boolean annoDalAl, Trattativa__c tratt, Map<String, String> fasePicklist,Map<String, String> tipoPicklist,Map<String, String> modalitaPicklist) {

            trattativa = tratt;
            sel = selezionata;
            annoDoppio = annoDalAl;
            fase = fasePicklist.get(tratt.Fase__c);
            tipo = tipoPicklist.get(tratt.Tipo_Trattativa__c);
            modalita = modalitaPicklist.get(tratt.Modalita_Recupero__c);
        }
    }

     public class CustomProgetti {

        public Boolean sel{get; set;}
        public Z_Progetto__c progetto{get; set;}

        public CustomProgetti (Boolean selezionato, Z_Progetto__c prg) {

            progetto = prg;
            sel = selezionato;
        }
    }

    public class CustomClientiCoinvolti {

        public Boolean sel{get; set;}
        public Z_Clienti_Coinvolti__c clCoinv{get; set;}

        public CustomClientiCoinvolti (Boolean selezionato, Z_Clienti_Coinvolti__c cc) {

            clCoinv = cc;
            sel = selezionato;
        }
    }

    public class CustomTeamAzione {

        public Boolean sel{get; set;}
        public Z_Team_Azione__c teamAz{get; set;}

        public CustomTeamAzione (Boolean selezionato, Z_Team_Azione__c ta) {

            teamAz = ta;
            sel = selezionato;
        }
    }

    public class CustomAccount {

        public Boolean sel{get; set;}
        public Account cliente{get; set;}
        public String stato{get; set;}

        public CustomAccount (Boolean selezionato, Account acc, String sta) {

            cliente = acc;
            sel = selezionato;
            stato = sta;
        }
    }

    public class CustomVerifiche {

        public Integer numAcc{get; set;}
        public Integer numAccTM{get; set;}
        public Integer numTratt{get; set;}
        public Integer numTeamVendTratt{get; set;}
        public Integer numTrattCh{get; set;}
        public Integer numPrg{get; set;}
        public Integer numPrgCC{get; set;}
        public Integer numPrgTAz{get; set;}

        public CustomVerifiche (Integer numAccVerif, Integer numAccTMVerif, Integer numTrattVerif,
                                Integer numTeamVendTrattVerif, Integer numTrattChVerif, Integer numPrgVerif,
                                Integer numPrgCCVerif, Integer numPrgTAzVerif) {

            numAcc = numAccVerif;
            numAccTM = numAccTMVerif;
            numTratt = numTrattVerif;
            numTeamVendTratt = numTeamVendTrattVerif;
            numTrattCh = numTrattChVerif;
            numPrg = numPrgVerif;
            numPrgCC = numPrgCCVerif;
            numPrgTAz = numPrgTAzVerif;

        }
    }

}