/**
*	Autore:			Andrea Borsani
*	Data creazione:	30/07/2018	
*	Descrizione:	Classe di utilità per opportunity team member
*
*	Classe di test: Test_Opportunity_New
*
**/
public class Util_OppTeamMember {
    
    public static final String TITOLARE_GG_RIF_PRINC 	= 'Titolare GG punto vendita principale';
    public static final String TITOLARE_SEDE_MO_PRINC	= 'Titolare sede invio MO principale';
    
    public static final String TITOLARE_CLIENTE   		= 'Titolare cliente';
  	public static final String TITOLARE_GG_RIF    		= 'Titolare GG punto vendita';
  	public static final String TITOLARE_SEDE_MO   		= 'Titolare sede invio MO';

	//01/07/2010:ABorsani aggiunta costante per associazione trattativa-progetto
	public static final String FTC_SECONDARIO     		= 'FTC Secondario';
	public static final String FTC_TEAM_AZIONE    		= 'FTC Team Azione';
	
	//15/05/2017:ABorsani: CRM-669: Inserire nel team Vendite Trattativa anche lo studio tecnico
	public static final String TITOLARE_ST       		= 'Titolare Studio Tecnico';
    
    //31/07/2018:ABorsani:
    public static final String COO_PROV_SEDE_GG			= 'CooProvGG';
    
    public static OpportunityTeamMember createOTM(Id userId, Id oppId, String role, String perm){
    	
		return new OpportunityTeamMember(UserId 				= userId,
        								OpportunityId 			= oppId,
        								TeamMemberRole 			= role,
        								OpportunityAccessLevel 	= perm
        								);
	}
	
}