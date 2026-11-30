# Firewall rules for the web server (adopted from the console-created defaults).
# Rules apply only to VMs carrying the matching network tag.

resource "google_compute_firewall" "allow_http" {
  name          = "default-allow-http"
  network       = "default"
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_compute_firewall" "allow_https" {
  name          = "default-allow-https"
  network       = "default"
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["https-server"]

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
}

# SSH only through Google's IAP proxy: port 22 is closed to the internet,
# and Google lets a connection through only for signed-in project members.
resource "google_project_service" "iap" {
  service            = "iap.googleapis.com"
  disable_on_destroy = false
}
resource "google_compute_firewall" "allow_ssh_iap" {
  name                    = "allow-ssh-from-iap"
  network                 = "default"
  description             = "SSH only via Identity-Aware Proxy"
  direction               = "INGRESS"
  priority                = 1000
  source_ranges           = ["35.235.240.0/20"]
  target_service_accounts = [google_service_account.web.email]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
