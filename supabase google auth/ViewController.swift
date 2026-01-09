
import UIKit
import SnapKit
import Combine

class ViewController: UIViewController {
    // AuthService instance
    private let authService = AuthService.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        setupContraints()
        
        observeAuthState()
        updateUIForAuthState()
    }
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Check Login State"
        label.textColor = .white
        return label
    }()
    
    private lazy var googleSignInButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Sign In Google", for: .normal)
        button.backgroundColor = .white
        button.layer.cornerRadius = 12
        button.addTarget(self, action: #selector(googleSignInButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var googleSignOutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Sign Out Google", for: .normal)
        button.backgroundColor = .white
        button.layer.cornerRadius = 12
        button.addTarget(self, action: #selector(googleSignOutButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private func configureUI(){
        view.backgroundColor = .black
        
        view.addSubview(statusLabel)
        view.addSubview(googleSignInButton)
        view.addSubview(googleSignOutButton)
    }
    
    private func setupContraints(){
        googleSignInButton.snp.makeConstraints{ make in
            make.center.equalToSuperview()
            make.leading.equalToSuperview().offset(30)
            make.trailing.equalToSuperview().offset(-30)
            make.height.equalTo(50)
        }
        statusLabel.snp.makeConstraints { make in
            make.bottom.equalTo(googleSignInButton.snp.top).offset(-40)
            make.leading.trailing.equalTo(googleSignInButton)
        }
        
        googleSignOutButton.snp.makeConstraints { make in
            make.top.equalTo(googleSignInButton.snp.bottom).offset(20)
            make.leading.trailing.equalTo(googleSignInButton)
            make.height.equalTo(50)
        }
    }
    
    
    // Auth Logic
    
    // check auth stream
    private func observeAuthState(){
        Task{
            for await (event, session) in authService.observeAuthStateChanges() {
                print("Auth Event: \(event), Session: \(session?.user.email ?? "nil")")
                await MainActor.run{
                    updateUIForAuthState()
                }
            }
        }
    }
    
    
    private func updateUIForAuthState(){
        Task {
            if await authService.isAuthenticated,
               let currentUser = await authService.currentUser{
                statusLabel.text = "Login\n(\(currentUser.email ?? "nil")"
                googleSignInButton.isHidden = true
                googleSignOutButton.isHidden = false
            } else {
                statusLabel.text = "LogOut"
                googleSignInButton.isHidden = false
                googleSignOutButton.isHidden = true
            }
        }
    }
    
    // Button Action
    @objc private func googleSignInButtonTapped(){
        Task{
            do{
                print("google Login")
                try await authService.signInWithGoogle()
            } catch{
                print("login Error")
                statusLabel.text = "Login failed: \(error.localizedDescription)"
            }
        }
    }
    
    @objc private func googleSignOutButtonTapped(){
        Task{
            do{
                print("google Logout")
                try await authService.signOut()
            } catch {
                print("Logout Error")
                statusLabel.text = "Logout failed: \(error.localizedDescription)"
            }
        }
        
    }
}

