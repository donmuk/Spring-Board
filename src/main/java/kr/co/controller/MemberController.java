package kr.co.controller;


import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import kr.co.service.MemberService;
import kr.co.vo.MemberVO;
import kr.co.vo.PasswordChangeForm;

@Controller
@RequestMapping("/member/*")
public class MemberController {

	private static final Logger logger = LoggerFactory.getLogger(MemberController.class);

	// 멤버 서비스 주입
	@Inject
	MemberService service;
	@Inject private kr.co.service.AuthorizationService authorization;

	// 비밀번호 인코더 주입
	@Inject
	BCryptPasswordEncoder pwdEncoder;

	// 회원가입 get
	@RequestMapping(value = "/register", method = RequestMethod.GET)
	public void getRegister() throws Exception {
		logger.info("get register");
	}

	// 회원가입 post
	@RequestMapping(value = "/register", method = RequestMethod.POST)
	public String postRegister(MemberVO vo, Model model) throws Exception {
		logger.info("post register");

		String userId = vo.getUserId() == null ? "" : vo.getUserId().trim();
		String userName = vo.getUserName() == null ? "" : vo.getUserName().trim();
		String userPass = vo.getUserPass();
		vo.setUserId(userId);
		vo.setUserName(userName);

		model.addAttribute("memberVO", vo);
		if (!userId.matches("[A-Za-z0-9_]{4,20}")) {
			model.addAttribute("registerError", "아이디는 영문, 숫자, 밑줄을 사용해 4~20자로 입력해 주세요.");
			return "member/register";
		}
		if (userPass == null || userPass.length() < 8 || userPass.length() > 72) {
			model.addAttribute("registerError", "비밀번호는 8~72자로 입력해 주세요.");
			return "member/register";
		}
		if (userName.isEmpty() || userName.length() > 30) {
			model.addAttribute("registerError", "이름은 30자 이내로 입력해 주세요.");
			return "member/register";
		}
		if (service.idChk(vo) > 0) {
			model.addAttribute("registerError", "이미 사용 중인 아이디입니다.");
			return "member/register";
		}

		vo.setUserPass(pwdEncoder.encode(userPass));
		service.register(vo);
		return "redirect:/";
	}

	// 로그인 post
	@RequestMapping(value = "/login", method = RequestMethod.POST)
	public String login(MemberVO vo, HttpSession session, RedirectAttributes rttr) throws Exception{
		logger.info("post login");

		session.getAttribute("member");
		MemberVO login = service.login(vo);
		boolean pwdMatch = login != null && vo.getUserPass() != null
				&& pwdEncoder.matches(vo.getUserPass(), login.getUserPass());

		if(login != null && pwdMatch == true && authorization.isAccountActive(login.getUserId())) {
			session.setAttribute("member", login);
		} else {
			session.setAttribute("member", null);
			rttr.addFlashAttribute("msg", false);
		}

		return "redirect:/";
	}

	// 로그아웃 post
	@RequestMapping(value = "/logout", method = RequestMethod.GET)
	public String logout(HttpSession session) throws Exception{

		session.invalidate();

		return "redirect:/";
	}

	// 회원정보 수정 get
	@RequestMapping(value="/memberUpdateView", method = RequestMethod.GET)
	public String registerUpdateView(HttpSession session) throws Exception{
		if (session.getAttribute("member") == null) {
			return "redirect:/";
		}
		return "member/memberUpdateView";
	}

	// 회원정보 수정  post
	@RequestMapping(value="/memberUpdate", method = RequestMethod.POST)
	public String registerUpdate(MemberVO vo, HttpSession session, RedirectAttributes rttr) throws Exception{
		MemberVO member = (MemberVO) session.getAttribute("member");
		if (member == null) {
			return "redirect:/";
		}

		MemberVO storedMember = service.login(member);
		if (storedMember == null || vo.getUserPass() == null
				|| !pwdEncoder.matches(vo.getUserPass(), storedMember.getUserPass())) {
			rttr.addFlashAttribute("memberError", "비밀번호가 일치하지 않습니다.");
			return "redirect:/member/memberUpdateView";
		}
		String userName = vo.getUserName() == null ? "" : vo.getUserName().trim();
		if (userName.isEmpty() || userName.length() > 30) {
			rttr.addFlashAttribute("memberError", "이름은 30자 이내로 입력해 주세요.");
			return "redirect:/member/memberUpdateView";
		}
		vo.setUserId(member.getUserId());
		vo.setUserName(userName);
		service.memberUpdate(vo);
		session.invalidate();
		return "redirect:/";
	}

	// 비밀번호 변경 post
	@RequestMapping(value="/passwordUpdate", method = RequestMethod.POST)
	public String passwordUpdate(PasswordChangeForm form, HttpSession session, RedirectAttributes rttr) throws Exception {
		MemberVO member = (MemberVO) session.getAttribute("member");
		if (member == null) {
			return "redirect:/";
		}

		MemberVO storedMember = service.login(member);
		if (storedMember == null || form.getCurrentPassword() == null
				|| !pwdEncoder.matches(form.getCurrentPassword(), storedMember.getUserPass())) {
			rttr.addFlashAttribute("passwordError", "현재 비밀번호가 일치하지 않습니다.");
			return "redirect:/member/memberUpdateView#password-change";
		}

		String newPassword = form.getNewPassword();
		if (newPassword == null || newPassword.length() < 8 || newPassword.length() > 72) {
			rttr.addFlashAttribute("passwordError", "새 비밀번호는 8~72자로 입력해 주세요.");
			return "redirect:/member/memberUpdateView#password-change";
		}
		if (!newPassword.equals(form.getConfirmPassword())) {
			rttr.addFlashAttribute("passwordError", "새 비밀번호가 일치하지 않습니다.");
			return "redirect:/member/memberUpdateView#password-change";
		}

		MemberVO passwordUpdate = new MemberVO();
		passwordUpdate.setUserId(member.getUserId());
		passwordUpdate.setUserPass(pwdEncoder.encode(newPassword));
		service.memberPasswordUpdate(passwordUpdate);
		member.setUserPass(passwordUpdate.getUserPass());
		rttr.addFlashAttribute("passwordMessage", "비밀번호가 변경되었습니다.");
		return "redirect:/member/memberUpdateView#password-change";
	}

	// 회원 탈퇴 get
	@RequestMapping(value="/memberDeleteView", method = RequestMethod.GET)
	public String memberDeleteView(HttpSession session) throws Exception{
		if (session.getAttribute("member") == null) {
			return "redirect:/";
		}
		return "member/memberDeleteView";
	}

	// 회원 탈퇴 post
	@RequestMapping(value="/memberDelete", method = RequestMethod.POST)
	public String memberDelete(MemberVO vo, HttpSession session, RedirectAttributes rttr) throws Exception{
		MemberVO member = (MemberVO) session.getAttribute("member");
		if (member == null) {
			return "redirect:/";
		}
		MemberVO storedMember = service.login(member);
		if (storedMember == null || vo.getUserPass() == null
				|| !pwdEncoder.matches(vo.getUserPass(), storedMember.getUserPass())) {
			rttr.addFlashAttribute("memberError", "비밀번호가 일치하지 않습니다.");
			return "redirect:/member/memberDeleteView";
		}
		vo.setUserId(member.getUserId());
		service.memberDelete(vo);
		session.invalidate();

		return "redirect:/";
	}

	// 패스워드 체크
	@ResponseBody
	@RequestMapping(value="/passChk", method = RequestMethod.POST)
	public boolean passChk(MemberVO vo, HttpSession session) throws Exception {
		MemberVO member = (MemberVO) session.getAttribute("member");
		if (member == null) {
			return false;
		}
		vo.setUserId(member.getUserId());
		MemberVO login = service.login(vo);
		return login != null && vo.getUserPass() != null
				&& pwdEncoder.matches(vo.getUserPass(), login.getUserPass());
	}

	// 아이디 중복 체크
	@ResponseBody
	@RequestMapping(value="/idChk", method = RequestMethod.POST)
	public int idChk(MemberVO vo) throws Exception {
		int result = service.idChk(vo);
		return result;
	}
}


